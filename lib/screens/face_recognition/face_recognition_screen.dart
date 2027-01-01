import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:face_verification/face_verification.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'face_recognition_controller.dart';

class FaceRecognitionScreen extends StatefulWidget {
  const FaceRecognitionScreen({super.key});

  @override
  State<FaceRecognitionScreen> createState() => _FaceRecognitionScreenState();
}

class _LiveRegistrationDialog extends StatefulWidget {
  const _LiveRegistrationDialog();

  @override
  State<_LiveRegistrationDialog> createState() =>
      _LiveRegistrationDialogState();
}

class _LiveRegistrationDialogState extends State<_LiveRegistrationDialog> {
  final TextEditingController _nameController = TextEditingController();

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Register this face'),
      content: TextField(
        controller: _nameController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Name',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Register')),
      ],
    );
  }
}

class _FaceRecognitionScreenState extends State<FaceRecognitionScreen>
    with WidgetsBindingObserver {
  final FaceRecognitionController _controller =
      Get.find<FaceRecognitionController>();
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _nameController = TextEditingController();
  final FaceVerification _faceVerification = FaceVerification.instance;

  final Map<String, String> _registeredFaces = {};
  final Map<String, String> _registeredPhotoPaths = {};
  CameraController? _cameraController;
  Uint8List? _liveAnnotatedImageBytes;
  List<String> _liveMatchedNames = [];
  List<String> _liveMatchedIds = [];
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
  bool _registrationPromptOpen = false;
  bool _handledUnregisteredDetection = false;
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
      await _controller.loadAttendance();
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

  Future<void> _openLiveCamera() async {
    if (_isBusy) return;
    if (_registeredFaces.isEmpty &&
        _controller.mode.value == FaceRecognitionMode.attendance) {
      _showStatus('Register a face before taking attendance.', isError: true);
      return;
    }

    setState(() {
      _isLiveCameraOpen = true;
      _cameraError = null;
      _statusMessage = null;
      _liveAnnotatedImageBytes = null;
      _liveFaceCount = 0;
      _liveMatchedNames = [];
      _liveMatchedIds = [];
      _handledUnregisteredDetection = false;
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
        _liveMatchedIds = result.userIds
            .where(_registeredFaces.containsKey)
            .toList();
        _liveMatchedNames = _liveMatchedIds
            .map((id) => _registeredFaces[id]!)
            .toList();
      });
      if (result.detectedFaceCount == 0) {
        _handledUnregisteredDetection = false;
      } else if (_controller.mode.value == FaceRecognitionMode.registration &&
          result.detectedFaceCount == 1 &&
          _liveMatchedIds.isEmpty &&
          !_handledUnregisteredDetection &&
          !_registrationPromptOpen) {
        _handledUnregisteredDetection = true;
        await _promptToRegisterLiveFace(sourcePath, controller);
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Live face recognition failed: $error\n$stackTrace');
    } finally {
      _isProcessingLiveFrame = false;
    }
  }

  Future<void> _promptToRegisterLiveFace(
    String imagePath,
    CameraController cameraController,
  ) async {
    if (_registrationPromptOpen || !mounted) return;
    _registrationPromptOpen = true;
    var streamPaused = false;
    try {
      if (cameraController.value.isStreamingImages) {
        await cameraController.stopImageStream();
        streamPaused = true;
      }
      if (!mounted) return;

      final name = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const _LiveRegistrationDialog(),
      );
      if (name == null || name.trim().isEmpty || !mounted) return;

      setState(() {
        _isBusy = true;
        _statusMessage = null;
      });
      final personId = _personIdFor(name.trim());
      await _faceVerification.registerFromImagePath(
        id: personId,
        imagePath: imagePath,
        imageId: 'sample_${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
      );
      var photoSaved = true;
      try {
        await _saveRegisteredPhoto(imagePath, personId);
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
            ? 'Registered a face for ${name.trim()}.'
            : 'Registered a face for ${name.trim()}, but could not save its profile photo.',
        isError: !photoSaved,
      );
    } on CameraException catch (error, stackTrace) {
      debugPrint('Could not pause registration camera: $error\n$stackTrace');
      _showStatus('Could not pause the live camera.', isError: true);
    } on Exception catch (error, stackTrace) {
      debugPrint('Live face registration failed: $error\n$stackTrace');
      _showStatus(
        'Could not register this face. Keep one clear face in view and try again.',
        isError: true,
      );
    } finally {
      _isBusy = false;
      _registrationPromptOpen = false;
      if (mounted) setState(() {});
      if (streamPaused && _isLiveCameraOpen && _isInForeground) {
        await _resumeLiveImageStream(cameraController);
      }
    }
  }

  Future<void> _markAttendance(String personId) async {
    final name = _registeredFaces[personId];
    if (name == null || _controller.isAttendanceMarked(personId)) return;
    try {
      final added = await _controller.markAttendance(personId, name);
      if (added) {
        _showStatus('Attendance confirmed for $name.');
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Could not save face attendance: $error\n$stackTrace');
      _showStatus(
        'Could not save attendance. Please try again.',
        isError: true,
      );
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

    if (_isLiveCameraOpen) {
      return _buildLiveCameraScreen();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Face Recognition')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Face registration and student attendance',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Register students using a photo or the live camera. Use live '
              'attendance to confirm each registered student once per day.',
            ),
            const SizedBox(height: 16),
            SegmentedButton<FaceRecognitionMode>(
              segments: const [
                ButtonSegment(
                  value: FaceRecognitionMode.registration,
                  label: Text('Registration'),
                  icon: Icon(Icons.person_add_alt_1),
                ),
                ButtonSegment(
                  value: FaceRecognitionMode.attendance,
                  label: Text('Attendance'),
                  icon: Icon(Icons.how_to_reg),
                ),
              ],
              selected: {_controller.mode.value},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  _controller.mode.value = selection.first;
                  setState(() {
                    _statusMessage = null;
                    _liveMatchedIds = [];
                    _liveMatchedNames = [];
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            if (_controller.mode.value == FaceRecognitionMode.registration)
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
                          FilledButton.tonalIcon(
                            onPressed: _isBusy || _isLiveCameraOpen
                                ? null
                                : _openLiveCamera,
                            icon: const Icon(Icons.videocam_outlined),
                            label: const Text('Live registration'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Student attendance',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Recognized students can confirm their attendance '
                        'from the live camera.',
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _isBusy || _isLiveCameraOpen
                            ? null
                            : _openLiveCamera,
                        icon: const Icon(Icons.videocam_outlined),
                        label: const Text('Live attendance'),
                      ),
                    ],
                  ),
                ),
              ),
            if (_controller.mode.value == FaceRecognitionMode.attendance) ...[
              const SizedBox(height: 16),
              Text(
                "Today's attendance log",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Obx(() {
                final logs = _controller.attendanceLogs;
                if (logs.isEmpty) {
                  return const Card(
                    child: ListTile(
                      leading: Icon(Icons.history),
                      title: Text('No attendance recorded today'),
                    ),
                  );
                }

                return Column(
                  children: [
                    for (final entry in logs)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.check_circle_outline),
                          title: Text(entry.name),
                          subtitle: Text(
                            DateFormat(
                              'dd MMM yyyy, hh:mm a',
                            ).format(entry.markedAt.toLocal()),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ],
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
            const SizedBox(height: 16),
            Text(
              'Registered students',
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
              'liveness checks. Confirm attendance only with appropriate '
              'permission. Registered face templates are stored locally.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveCameraScreen() {
    final controller = _cameraController;
    final annotatedImageBytes = _liveAnnotatedImageBytes;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _controller.mode.value == FaceRecognitionMode.registration
              ? 'Live registration'
              : 'Live attendance',
        ),
        actions: [
          IconButton(
            tooltip: 'Close camera',
            onPressed: _isBusy ? null : _closeLiveCamera,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ClipRect(
              child: controller != null && controller.value.isInitialized
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        CameraPreview(controller),
                        if (annotatedImageBytes != null)
                          Image.memory(
                            annotatedImageBytes,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          ),
                      ],
                    )
                  : ColoredBox(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: Center(
                        child: _cameraError != null
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  _cameraError!,
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : const CircularProgressIndicator(),
                      ),
                    ),
            ),
          ),
          if (_cameraError case final error?)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            )
          else if (_controller.mode.value == FaceRecognitionMode.attendance)
            _buildLiveAttendanceCards()
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _liveMatchedNames.isEmpty
                    ? (_liveFaceCount == 0
                          ? 'Scanning for a face...'
                          : 'No registered match. Keep one face in view to register.')
                    : 'Recognized: ${_liveMatchedNames.join(', ')}',
                textAlign: TextAlign.center,
              ),
            ),
          if (_statusMessage case final message?)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _statusIsError
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLiveAttendanceCards() {
    return Obx(() {
      if (!_controller.attendanceReady.value) {
        return const Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        );
      }

      if (_liveMatchedIds.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            _liveFaceCount == 0
                ? 'Scanning for registered students...'
                : 'No registered student match.',
            textAlign: TextAlign.center,
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final personId in _liveMatchedIds)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.face_retouching_natural),
                  title: Text(_registeredFaces[personId] ?? 'Student'),
                  subtitle: Text(
                    _controller.isAttendanceMarked(personId)
                        ? 'Attendance already confirmed'
                        : 'Registered student detected',
                  ),
                  trailing: _controller.isAttendanceMarked(personId)
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : _controller.pendingAttendanceIds.contains(personId)
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : FilledButton(
                          onPressed: () => _markAttendance(personId),
                          child: const Text("I'm in"),
                        ),
                ),
              ),
          ],
        ),
      );
    });
  }
}
