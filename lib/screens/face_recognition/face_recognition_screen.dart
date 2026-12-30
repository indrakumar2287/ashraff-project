import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:face_verification/face_verification.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FaceRecognitionScreen extends StatefulWidget {
  const FaceRecognitionScreen({super.key});

  @override
  State<FaceRecognitionScreen> createState() => _FaceRecognitionScreenState();
}

class _FaceRecognitionScreenState extends State<FaceRecognitionScreen>
    with WidgetsBindingObserver {
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _nameController = TextEditingController();
  final FaceVerification _faceVerification = FaceVerification.instance;

  final Map<String, String> _registeredFaces = {};
  final Map<String, String> _registeredPhotoPaths = {};
  CameraController? _cameraController;
  Uint8List? _liveAnnotatedImageBytes;
  String? _recognizedImagePath;
  List<String> _recognizedNames = [];
  List<String> _liveMatchedNames = [];
  int _liveFaceCount = 0;
  bool _isProcessingLiveFrame = false;
  bool _isInitializing = true;
  bool _isReady = false;
  bool _isBusy = false;
  bool _isLiveCameraOpen = false;
  bool _isCameraInitializing = false;
  bool _isInForeground = true;
  bool _isDisposed = false;
  bool _statusIsError = false;
  String? _statusMessage;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initializeRecognition());
  }

  Future<void> _initializeRecognition() async {
    try {
      await _faceVerification.init(numThreads: 2);
      _isReady = true;
      await _refreshRegisteredFaces();
      _statusMessage = null;
    } on ArgumentError catch (error, stackTrace) {
      debugPrint(
        'Could not load the TensorFlow Lite runtime: $error\n$stackTrace',
      );
      _showStatus(
        'Could not load the Android face-recognition runtime. Rebuild and '
        'reinstall the app, then try again.',
        isError: true,
      );
    } on Exception catch (error, stackTrace) {
      debugPrint('Could not initialize face recognition: $error\n$stackTrace');
      _showStatus('Could not initialize face recognition.', isError: true);
    } finally {
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  Future<void> _refreshRegisteredFaces() async {
    final records = await _faceVerification.listRegisteredAsync();
    final registeredFaces = <String, String>{};
    for (final record in records) {
      final name = record.name?.trim();
      registeredFaces.putIfAbsent(
        record.id,
        () => name == null || name.isEmpty ? _displayId(record.id) : name,
      );
    }
    final registeredPhotoPaths = await _loadRegisteredPhotoPaths(
      records.map((record) => record.id),
    );
    if (mounted) {
      setState(() {
        _registeredFaces
          ..clear()
          ..addAll(registeredFaces);
        _registeredPhotoPaths
          ..clear()
          ..addAll(registeredPhotoPaths);
      });
    }
  }

  Future<Directory> _profilePhotosDirectory() async {
    final appDirectory = await getApplicationSupportDirectory();
    final directory = Directory(
      p.join(appDirectory.path, 'face_recognition_profiles'),
    );
    await directory.create(recursive: true);
    return directory;
  }

  Future<Map<String, String>> _loadRegisteredPhotoPaths(
    Iterable<String> personIds,
  ) async {
    final directory = await _profilePhotosDirectory();
    final paths = <String, String>{};
    final profiles = <String, List<File>>{};
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File) continue;
      final filename = p.basename(entity.path);
      for (final personId in personIds) {
        final prefix = _profilePhotoPrefix(personId);
        if (filename.startsWith(prefix)) {
          profiles.putIfAbsent(personId, () => []).add(entity);
          break;
        }
      }
    }

    for (final entry in profiles.entries) {
      entry.value.sort(
        (first, second) =>
            second.lastModifiedSync().compareTo(first.lastModifiedSync()),
      );
      paths[entry.key] = entry.value.first.path;
    }
    return paths;
  }

  String _profilePhotoPrefix(String personId) {
    final encodedId = personId.codeUnits
        .map((unit) => unit.toRadixString(16).padLeft(4, '0'))
        .join();
    return 'profile_${encodedId}_';
  }

  Future<void> _saveRegisteredPhoto(String sourcePath, String personId) async {
    final directory = await _profilePhotosDirectory();
    final extension = p.extension(sourcePath);
    final filename =
        '${_profilePhotoPrefix(personId)}${DateTime.now().microsecondsSinceEpoch}'
        '${extension.isEmpty ? '.jpg' : extension}';
    final profile = File(p.join(directory.path, filename));
    final staged = File('${profile.path}.pending');
    try {
      await File(sourcePath).copy(staged.path);
      await staged.rename(profile.path);
    } on Exception {
      try {
        if (await staged.exists()) await staged.delete();
      } on FileSystemException catch (error, stackTrace) {
        debugPrint(
          'Could not clean up staged profile photo: $error\n$stackTrace',
        );
      }
      rethrow;
    }

    final oldPath = _registeredPhotoPaths[personId];
    if (oldPath != null && oldPath != profile.path) {
      final oldPhoto = File(oldPath);
      try {
        if (await oldPhoto.exists()) await oldPhoto.delete();
      } on FileSystemException catch (error, stackTrace) {
        debugPrint('Could not remove old profile photo: $error\n$stackTrace');
      }
    }
  }

  Future<void> _pickAndRegister(ImageSource source) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showStatus('Enter a name before registering a face.', isError: true);
      return;
    }

    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    try {
      final image = await _imagePicker.pickImage(source: source);
      if (image == null) return;

      final personId = _personIdFor(name);
      await _faceVerification.registerFromImagePath(
        id: personId,
        imagePath: image.path,
        imageId: 'sample_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
      );
      var photoSaved = true;
      try {
        await _saveRegisteredPhoto(image.path, personId);
      } on Exception catch (error, stackTrace) {
        debugPrint(
          'Face registered, but profile photo could not be saved: '
          '$error\n$stackTrace',
        );
        photoSaved = false;
      }
      await _refreshRegisteredFaces();
      _showStatus(
        photoSaved
            ? 'Registered a face for $name.'
            : 'Registered a face for $name, but could not save its profile photo.',
        isError: !photoSaved,
      );
    } on Exception catch (error, stackTrace) {
      debugPrint('Face registration failed: $error\n$stackTrace');
      _showStatus(
        'Could not register this face. Use a clear photo with one visible face.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _pickAndRecognize(ImageSource source) async {
    if (_registeredFaces.isEmpty) {
      _showStatus(
        'Register a face before checking for a match.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isBusy = true;
      _statusMessage = null;
      _recognizedImagePath = null;
      _recognizedNames = [];
    });
    try {
      final image = await _imagePicker.pickImage(source: source);
      if (image == null) return;
      await _recognizeImage(image.path);
    } on Exception catch (error, stackTrace) {
      debugPrint('Face recognition failed: $error\n$stackTrace');
      _showStatus('Could not analyze this image.', isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _recognizeImage(String imagePath) async {
    final result = await _faceVerification
        .identifyAllUsersFromImagePathWithBoundingBoxes(
          imagePath: imagePath,
          threshold: 0.70,
        );
    final names = result.userIds
        .map((id) => _registeredFaces[id] ?? _displayId(id))
        .toList();
    if (mounted) {
      setState(() {
        _recognizedImagePath = result.annotatedImagePath;
        _recognizedNames = names;
      });
    }

    _showStatus(
      result.detectedFaceCount == 0
          ? 'No faces were detected in this image.'
          : names.isEmpty
          ? 'Detected ${result.detectedFaceCount} face(s), but none matched a registered person.'
          : 'Match found: ${names.join(', ')}',
      isError: result.detectedFaceCount > 0 && names.isEmpty,
    );
  }

  Future<void> _openLiveCamera() async {
    if (_isBusy) return;
    if (_registeredFaces.isEmpty) {
      _showStatus(
        'Register a face before checking for a match.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isLiveCameraOpen = true;
      _cameraError = null;
      _statusMessage = null;
      _liveAnnotatedImageBytes = null;
      _liveFaceCount = 0;
      _liveMatchedNames = [];
      _recognizedImagePath = null;
      _recognizedNames = [];
    });
    await _initializeLiveCamera();
  }

  Future<void> _initializeLiveCamera() async {
    if (_isDisposed ||
        !_isInForeground ||
        !_isLiveCameraOpen ||
        _isCameraInitializing ||
        _cameraController != null) {
      return;
    }

    _isCameraInitializing = true;
    if (mounted) {
      setState(() {
        _cameraError = null;
      });
    }

    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('no-camera', 'No camera is available.');
      }

      final camera = cameras.firstWhere(
        (description) => description.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      _cameraController = controller;
      await controller.initialize();

      if (_isDisposed || !_isInForeground || !_isLiveCameraOpen) {
        await _disposeCamera();
      } else {
        await _startLiveImageStream(controller);
      }
    } on CameraException catch (error, stackTrace) {
      debugPrint('Could not open face-recognition camera: $error\n$stackTrace');
      if (identical(_cameraController, controller)) {
        await _disposeCamera();
      }
      if (mounted) {
        setState(() {
          _cameraError = error.description ?? 'Could not open the camera.';
        });
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Could not open face-recognition camera: $error\n$stackTrace');
      if (identical(_cameraController, controller)) {
        await _disposeCamera();
      }
      if (mounted) {
        setState(() {
          _cameraError = 'Could not open the camera.';
        });
      }
    } finally {
      _isCameraInitializing = false;
      if (mounted) setState(() {});
      if (_cameraController == null &&
          _cameraError == null &&
          _isInForeground &&
          _isLiveCameraOpen) {
        unawaited(_initializeLiveCamera());
      }
    }
  }

  Future<void> _startLiveImageStream(CameraController controller) async {
    if (controller.value.isStreamingImages) return;
    await controller.startImageStream(_processLiveCameraFrame);
  }

  void _processLiveCameraFrame(CameraImage cameraImage) {
    if (_isDisposed ||
        !mounted ||
        _isBusy ||
        _isProcessingLiveFrame ||
        _cameraError != null ||
        !_isLiveCameraOpen) {
      return;
    }

    final controller = _cameraController;
    if (controller == null ||
        cameraImage.format.group != ImageFormatGroup.nv21 ||
        cameraImage.planes.length != 1) {
      setState(() {
        _cameraError = 'This device returned an unsupported camera format.';
      });
      return;
    }

    final plane = cameraImage.planes.first;
    _isProcessingLiveFrame = true;
    unawaited(_recognizeLiveFrame(cameraImage, plane, controller));
  }

  Future<void> _recognizeLiveFrame(
    CameraImage cameraImage,
    Plane plane,
    CameraController controller,
  ) async {
    try {
      final frame = _nv21ToImage(cameraImage, plane);
      if (frame == null) {
        if (mounted) {
          setState(() {
            _cameraError = 'This device returned an incomplete camera frame.';
          });
        }
        return;
      }

      final deviceDegrees = _deviceOrientationDegrees(
        controller.value.deviceOrientation,
      );
      final sensorDegrees = controller.description.sensorOrientation;
      final isFrontCamera =
          controller.description.lensDirection == CameraLensDirection.front;
      final rotationDegrees = isFrontCamera
          ? (sensorDegrees + deviceDegrees) % 360
          : (sensorDegrees - deviceDegrees + 360) % 360;
      var orientedFrame = img.copyRotate(frame, angle: rotationDegrees);
      if (isFrontCamera) orientedFrame = img.flipHorizontal(orientedFrame);

      final temporaryDirectory = await getTemporaryDirectory();
      final sourcePath = p.join(
        temporaryDirectory.path,
        'face_recognition_live_frame.jpg',
      );
      final outputPath = p.join(
        temporaryDirectory.path,
        'face_recognition_live_annotated.jpg',
      );
      await File(
        sourcePath,
      ).writeAsBytes(img.encodeJpg(orientedFrame, quality: 72), flush: false);

      final result = await _faceVerification
          .identifyAllUsersFromImagePathWithBoundingBoxes(
            imagePath: sourcePath,
            outputPath: outputPath,
            threshold: 0.70,
          );
      if (!mounted || !_isLiveCameraOpen || !_isInForeground) return;

      setState(() {
        _liveAnnotatedImageBytes = result.annotatedImageBytes;
        _liveFaceCount = result.detectedFaceCount;
        _cameraError = null;
        _liveMatchedNames = result.userIds
            .map((id) => _registeredFaces[id] ?? _displayId(id))
            .toList();
      });
    } on Exception catch (error, stackTrace) {
      debugPrint('Live face recognition failed: $error\n$stackTrace');
    } finally {
      _isProcessingLiveFrame = false;
    }
  }

  img.Image? _nv21ToImage(CameraImage cameraImage, Plane plane) {
    final width = cameraImage.width;
    final height = cameraImage.height;
    final yStride = plane.bytesPerRow;
    final uvOffset = yStride * height;
    final maxDimension = math.max(width, height);
    final sampleStep = math.max(1, (maxDimension / 720).ceil());
    final outputWidth = (width / sampleStep).floor();
    final outputHeight = (height / sampleStep).floor();
    if (outputWidth < 1 || outputHeight < 1) return null;

    final output = img.Image(width: outputWidth, height: outputHeight);
    final bytes = plane.bytes;
    for (var y = 0; y < outputHeight; y++) {
      final sourceY = y * sampleStep;
      for (var x = 0; x < outputWidth; x++) {
        final sourceX = x * sampleStep;
        final yIndex = sourceY * yStride + sourceX;
        final uvIndex = uvOffset + (sourceY >> 1) * yStride + (sourceX & ~1);
        if (yIndex >= bytes.length || uvIndex + 1 >= bytes.length) {
          return null;
        }

        final luminance = math.max(0, bytes[yIndex] - 16);
        final v = bytes[uvIndex] - 128;
        final u = bytes[uvIndex + 1] - 128;
        final red = ((298 * luminance + 409 * v + 128) >> 8).clamp(0, 255);
        final green = ((298 * luminance - 100 * u - 208 * v + 128) >> 8).clamp(
          0,
          255,
        );
        final blue = ((298 * luminance + 516 * u + 128) >> 8).clamp(0, 255);
        output.setPixelRgb(x, y, red, green, blue);
      }
    }
    return output;
  }

  int _deviceOrientationDegrees(DeviceOrientation orientation) {
    return switch (orientation) {
      DeviceOrientation.portraitUp => 0,
      DeviceOrientation.landscapeLeft => 90,
      DeviceOrientation.portraitDown => 180,
      DeviceOrientation.landscapeRight => 270,
    };
  }

  Future<void> _captureAndRecognize() async {
    final controller = _cameraController;
    if (_isBusy || controller == null || !controller.value.isInitialized) {
      return;
    }

    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    try {
      await _pauseLiveImageStream(controller);
      final image = await controller.takePicture();
      await _recognizeImage(image.path);
    } on CameraException catch (error, stackTrace) {
      debugPrint(
        'Could not capture face-recognition image: $error\n$stackTrace',
      );
      _showStatus('Could not capture an image.', isError: true);
    } on Exception catch (error, stackTrace) {
      debugPrint('Live face recognition failed: $error\n$stackTrace');
      _showStatus('Could not analyze this image.', isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
      if (_isLiveCameraOpen && _isInForeground) {
        await _resumeLiveImageStream(controller);
      }
    }
  }

  Future<void> _pauseLiveImageStream(CameraController controller) async {
    if (!controller.value.isStreamingImages) return;
    try {
      await controller.stopImageStream();
    } on CameraException catch (error, stackTrace) {
      debugPrint(
        'Could not pause face-recognition stream: $error\n$stackTrace',
      );
    }
    while (_isProcessingLiveFrame) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
  }

  Future<void> _resumeLiveImageStream(CameraController controller) async {
    if (_isDisposed ||
        !_isLiveCameraOpen ||
        !controller.value.isInitialized ||
        controller.value.isStreamingImages) {
      return;
    }
    try {
      await _startLiveImageStream(controller);
    } on CameraException catch (error, stackTrace) {
      debugPrint(
        'Could not resume face-recognition stream: $error\n$stackTrace',
      );
      if (mounted) {
        setState(() {
          _cameraError = error.description ?? 'Could not resume the camera.';
        });
      }
    }
  }

  Future<void> _closeLiveCamera() async {
    setState(() {
      _isLiveCameraOpen = false;
      _cameraError = null;
    });
    await _disposeCamera();
  }

  Future<void> _disposeCamera() async {
    final controller = _cameraController;
    _cameraController = null;
    if (controller == null) return;

    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
      await controller.dispose();
    } on CameraException catch (error, stackTrace) {
      debugPrint(
        'Could not release face-recognition camera: $error\n$stackTrace',
      );
    }
  }

  Future<void> _deleteRegisteredFace(String personId) async {
    final name = _registeredFaces[personId] ?? _displayId(personId);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove registered face?'),
        content: Text('All face samples for $name will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    var photoRemoved = true;
    try {
      await _faceVerification.deleteUserFaces(personId);
      final photoPath = _registeredPhotoPaths[personId];
      if (photoPath != null) {
        final photo = File(photoPath);
        try {
          if (await photo.exists()) await photo.delete();
        } on FileSystemException catch (error, stackTrace) {
          debugPrint(
            'Face removed, but profile photo could not be deleted: '
            '$error\n$stackTrace',
          );
          photoRemoved = false;
        }
      }
      await _refreshRegisteredFaces();
      _showStatus(
        photoRemoved
            ? 'Removed the registered face for $name.'
            : 'Removed the face for $name, but could not delete its profile photo.',
        isError: !photoRemoved,
      );
    } on Exception catch (error, stackTrace) {
      debugPrint('Could not remove registered face: $error\n$stackTrace');
      _showStatus('Could not remove this registered face.', isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showStatus(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _statusIsError = isError;
    });
  }

  String _personIdFor(String name) {
    final normalizedName = name.toLowerCase();
    for (final entry in _registeredFaces.entries) {
      if (entry.value.toLowerCase() == normalizedName) return entry.key;
    }
    return 'person_${DateTime.now().microsecondsSinceEpoch}';
  }

  String _displayId(String personId) => personId.replaceFirst('person_', '');

  Widget _registeredAvatar(String personId) {
    final photoPath = _registeredPhotoPaths[personId];
    if (photoPath == null) {
      return const CircleAvatar(child: Icon(Icons.person_outline));
    }
    return CircleAvatar(backgroundImage: FileImage(File(photoPath)));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isInForeground = true;
      if (_isLiveCameraOpen) unawaited(_initializeLiveCamera());
    } else {
      _isInForeground = false;
      unawaited(_disposeCamera());
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _nameController.dispose();
    unawaited(_disposeCamera());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return Scaffold(
        appBar: AppBar(title: const Text('Face Recognition')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!_isReady) {
      return Scaffold(
        appBar: AppBar(title: const Text('Face Recognition')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _statusMessage ?? 'Face recognition is unavailable.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _isInitializing = true;
                      _statusMessage = null;
                    });
                    unawaited(_initializeRecognition());
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Face Recognition')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Register and check a face',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Face matching runs on this device. Register a clear, single-face '
            'photo, then check another photo or see face boxes and names on '
            'the live camera preview.',
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Register a face',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    enabled: !_isBusy && !_isLiveCameraOpen,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Person name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _isBusy || _isLiveCameraOpen
                            ? null
                            : () => _pickAndRegister(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Register with camera'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy || _isLiveCameraOpen
                            ? null
                            : () => _pickAndRegister(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Register from gallery'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Check for a match',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isBusy || _isLiveCameraOpen
                            ? null
                            : () => _pickAndRecognize(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Check gallery image'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy || _isLiveCameraOpen
                            ? null
                            : () => _pickAndRecognize(ImageSource.camera),
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: const Text('Check camera photo'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _isBusy || _isLiveCameraOpen
                            ? null
                            : _openLiveCamera,
                        icon: const Icon(Icons.videocam_outlined),
                        label: const Text('Live camera'),
                      ),
                    ],
                  ),
                  if (_isLiveCameraOpen) ...[
                    const SizedBox(height: 16),
                    _buildLiveCameraPanel(),
                  ],
                ],
              ),
            ),
          ),
          if (_isBusy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (_statusMessage case final message?) ...[
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                color: _statusIsError
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (_recognizedImagePath case final imagePath?) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: Colors.black87,
                child: SizedBox(
                  height: 300,
                  child: Image.file(File(imagePath), fit: BoxFit.contain),
                ),
              ),
            ),
            if (_recognizedNames.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Recognized: ${_recognizedNames.join(', ')}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
          ],
          const SizedBox(height: 16),
          Text(
            'Registered faces',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_registeredFaces.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.face_retouching_off),
                title: Text('No faces registered yet'),
              ),
            )
          else
            for (final entry in _registeredFaces.entries)
              Card(
                child: ListTile(
                  leading: _registeredAvatar(entry.key),
                  title: Text(entry.value),
                  subtitle: Text('ID: ${entry.key}'),
                  trailing: IconButton(
                    tooltip: 'Remove registered face',
                    onPressed: _isBusy
                        ? null
                        : () => _deleteRegisteredFace(entry.key),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              ),
          const SizedBox(height: 8),
          const Text(
            'Face matching can make mistakes and this module does not perform '
            'liveness checks. Do not use it as the sole security or access '
            'control method. Registered face templates are stored locally.',
          ),
        ],
      ),
    );
  }

  Widget _buildLiveCameraPanel() {
    final controller = _cameraController;
    final annotatedImageBytes = _liveAnnotatedImageBytes;
    final liveMessage = _liveFaceCount == 0
        ? 'Scanning for faces...'
        : _liveMatchedNames.isEmpty
        ? 'Detected $_liveFaceCount face(s); no registered match.'
        : 'Recognized: ${_liveMatchedNames.join(', ')}';
    return Column(
      children: [
        if (controller != null && controller.value.isInitialized)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: CameraPreview(
                controller,
                child: annotatedImageBytes == null
                    ? null
                    : Image.memory(
                        annotatedImageBytes,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
              ),
            ),
          )
        else
          Container(
            height: 240,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: _cameraError != null
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _cameraError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  )
                : const CircularProgressIndicator(),
          ),
        if (controller != null && controller.value.isInitialized) ...[
          const SizedBox(height: 8),
          if (_cameraError case final error?)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                liveMessage,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            FilledButton.icon(
              onPressed:
                  _isBusy ||
                      controller == null ||
                      !controller.value.isInitialized
                  ? null
                  : _captureAndRecognize,
              icon: const Icon(Icons.center_focus_strong),
              label: const Text('Check this face'),
            ),
            TextButton(
              onPressed: _isBusy ? null : _closeLiveCamera,
              child: const Text('Close camera'),
            ),
          ],
        ),
      ],
    );
  }
}
