import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class LiveFaceDetectionScreen extends StatefulWidget {
  const LiveFaceDetectionScreen({super.key});

  @override
  State<LiveFaceDetectionScreen> createState() =>
      _LiveFaceDetectionScreenState();
}

class _LiveFaceDetectionScreenState extends State<LiveFaceDetectionScreen>
    with WidgetsBindingObserver {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.fast,
    ),
  );
  final Map<DeviceOrientation, int> _orientationDegrees = const {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  CameraController? _cameraController;
  List<Face> _faces = [];
  Size? _frameSize;
  InputImageRotation? _frameRotation;
  CameraLensDirection _lensDirection = CameraLensDirection.front;
  Future<void>? _activeDetection;
  bool _isInitializing = true;
  bool _isProcessingFrame = false;
  bool _isStartingStream = false;
  bool _isInForeground = true;
  bool _isDisposed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initializeCamera());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isInForeground = true;
      unawaited(_resumeCamera());
    } else {
      _isInForeground = false;
      unawaited(_pauseCamera());
    }
  }

  Future<void> _initializeCamera() async {
    if (_isDisposed || _cameraController != null) return;

    if (!Platform.isAndroid) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Live camera detection is currently Android-only.';
          _isInitializing = false;
        });
      }
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'No camera is available on this device.';
            _isInitializing = false;
          });
        }
        return;
      }

      final camera = cameras.firstWhere(
        (description) => description.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      _cameraController = controller;
      _lensDirection = camera.lensDirection;

      await controller.initialize();
      if (_isDisposed || !_isInForeground) return;
      await _startImageStream(controller);
    } on CameraException catch (error, stackTrace) {
      debugPrint('Could not start live face detection: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _errorMessage = error.description ?? 'Could not open the camera.';
        });
      }
      await _disposeCamera();
    } finally {
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  Future<void> _pauseCamera() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isStreamingImages) return;

    try {
      await controller.stopImageStream();
    } on CameraException catch (error, stackTrace) {
      debugPrint('Could not pause the camera stream: $error\n$stackTrace');
    }
  }

  Future<void> _resumeCamera() async {
    final controller = _cameraController;
    if (_isDisposed || controller == null || !controller.value.isInitialized) {
      await _initializeCamera();
      return;
    }
    try {
      await _startImageStream(controller);
    } on CameraException catch (error, stackTrace) {
      debugPrint('Could not resume the camera stream: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _errorMessage = error.description ?? 'Could not resume the camera.';
        });
      }
    }
  }

  Future<void> _startImageStream(CameraController controller) async {
    if (_isStartingStream || controller.value.isStreamingImages) return;

    _isStartingStream = true;
    try {
      await controller.startImageStream(_onCameraImage);
    } finally {
      _isStartingStream = false;
    }

    if (_isDisposed || !_isInForeground) await _pauseCamera();
  }

  void _onCameraImage(CameraImage cameraImage) {
    if (_isDisposed ||
        !mounted ||
        _isProcessingFrame ||
        _errorMessage != null) {
      return;
    }

    final inputImage = _inputImageFromCameraImage(cameraImage);
    if (inputImage == null) {
      setState(() {
        _errorMessage = 'This device returned an unsupported camera format.';
      });
      return;
    }

    _isProcessingFrame = true;
    _activeDetection = _detectFaces(inputImage);
  }

  InputImage? _inputImageFromCameraImage(CameraImage cameraImage) {
    final controller = _cameraController;
    if (controller == null ||
        cameraImage.format.group != ImageFormatGroup.nv21 ||
        cameraImage.planes.length != 1) {
      return null;
    }

    final deviceDegrees =
        _orientationDegrees[controller.value.deviceOrientation];
    if (deviceDegrees == null) return null;

    final sensorDegrees = controller.description.sensorOrientation;
    final rotationDegrees =
        controller.description.lensDirection == CameraLensDirection.front
        ? (sensorDegrees + deviceDegrees) % 360
        : (sensorDegrees - deviceDegrees + 360) % 360;
    final rotation = InputImageRotationValue.fromRawValue(rotationDegrees);
    if (rotation == null) return null;

    final plane = cameraImage.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(cameraImage.width.toDouble(), cameraImage.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  Future<void> _detectFaces(InputImage inputImage) async {
    try {
      final faces = await _faceDetector.processImage(inputImage);
      if (!mounted) return;
      setState(() {
        _faces = faces;
        _frameSize = inputImage.metadata!.size;
        _frameRotation = inputImage.metadata!.rotation;
      });
    } on Exception catch (error, stackTrace) {
      debugPrint('Live face detection failed: $error\n$stackTrace');
      if (mounted) {
        setState(() => _errorMessage = 'Could not analyze the camera frame.');
      }
    } finally {
      _isProcessingFrame = false;
    }
  }

  Future<void> _disposeCamera() async {
    final controller = _cameraController;
    _cameraController = null;
    if (controller == null) return;

    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } on CameraException catch (error, stackTrace) {
      debugPrint('Could not dispose the camera: $error\n$stackTrace');
    }
    try {
      await controller.dispose();
    } on CameraException catch (error, stackTrace) {
      debugPrint('Could not release the camera: $error\n$stackTrace');
    }
  }

  Future<void> _disposeResources() async {
    await _disposeCamera();
    await _activeDetection;
    await _faceDetector.close();
  }

  Future<void> _retryCamera() async {
    await _disposeCamera();
    if (!mounted || _isDisposed) return;
    setState(() {
      _errorMessage = null;
      _isInitializing = true;
    });
    await _initializeCamera();
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_disposeResources());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraController;

    return Scaffold(
      appBar: AppBar(title: const Text('Live Face Detection')),
      body: _isInitializing
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => unawaited(_retryCamera()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : controller == null
          ? const Center(child: Text('Camera is not available.'))
          : ColoredBox(
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: CameraPreview(
                      controller,
                      child: CustomPaint(
                        painter: _LiveFacePainter(
                          faces: _faces,
                          frameSize: _frameSize,
                          rotation: _frameRotation,
                          lensDirection: _lensDirection,
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          _faces.isEmpty
                              ? 'No face detected'
                              : '${_faces.length} '
                                    '${_faces.length == 1 ? 'face' : 'faces'} '
                                    'detected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LiveFacePainter extends CustomPainter {
  const _LiveFacePainter({
    required this.faces,
    required this.frameSize,
    required this.rotation,
    required this.lensDirection,
  });

  final List<Face> faces;
  final Size? frameSize;
  final InputImageRotation? rotation;
  final CameraLensDirection lensDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final sourceSize = frameSize;
    final imageRotation = rotation;
    if (sourceSize == null || imageRotation == null) return;

    final paint = Paint()
      ..color = Colors.lightGreenAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    double mapX(double x) {
      if (imageRotation == InputImageRotation.rotation90deg) {
        return x * size.width / sourceSize.height;
      }
      if (imageRotation == InputImageRotation.rotation270deg) {
        return size.width - x * size.width / sourceSize.height;
      }
      final mapped = x * size.width / sourceSize.width;
      return lensDirection == CameraLensDirection.front
          ? size.width - mapped
          : mapped;
    }

    double mapY(double y) {
      if (imageRotation == InputImageRotation.rotation90deg ||
          imageRotation == InputImageRotation.rotation270deg) {
        return y * size.height / sourceSize.width;
      }
      return y * size.height / sourceSize.height;
    }

    for (final face in faces) {
      final bounds = face.boundingBox;
      final firstX = mapX(bounds.left);
      final secondX = mapX(bounds.right);
      canvas.drawRect(
        Rect.fromLTRB(
          math.min(firstX, secondX),
          mapY(bounds.top),
          math.max(firstX, secondX),
          mapY(bounds.bottom),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LiveFacePainter oldDelegate) =>
      oldDelegate.faces != faces ||
      oldDelegate.frameSize != frameSize ||
      oldDelegate.rotation != rotation ||
      oldDelegate.lensDirection != lensDirection;
}
