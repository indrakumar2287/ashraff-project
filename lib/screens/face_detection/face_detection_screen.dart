import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:shopping_app/route_names.dart';

class FaceDetectionScreen extends StatefulWidget {
  const FaceDetectionScreen({super.key});

  @override
  State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
}

class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableLandmarks: true,
    ),
  );

  String? _imagePath;
  Size? _imageSize;
  List<Face> _faces = [];
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void dispose() {
    unawaited(_faceDetector.close());
    super.dispose();
  }

  Future<void> _pickAndDetect(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        _isProcessing = true;
        _imagePath = image.path;
        _imageSize = null;
        _faces = [];
        _errorMessage = null;
      });

      final bytes = await File(image.path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final imageSize = Size(
        frame.image.width.toDouble(),
        frame.image.height.toDouble(),
      );
      frame.image.dispose();
      codec.dispose();

      final faces = await _faceDetector.processImage(
        InputImage.fromFilePath(image.path),
      );

      if (!mounted) return;
      setState(() {
        _imageSize = imageSize;
        _faces = faces;
      });
    } on Exception catch (error, stackTrace) {
      debugPrint('Face detection failed: $error\n$stackTrace');
      if (mounted) {
        setState(() => _errorMessage = 'Could not analyze this image.');
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Face Detection')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Try it out', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Choose a photo and ML Kit will locate faces on the device. '
            'This detects face locations and a few features; it does not '
            'recognize or identify who someone is.',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => Get.toNamed(RouteNames.liveFaceDetection),
                icon: const Icon(Icons.videocam_outlined),
                label: const Text('Live camera'),
              ),
              FilledButton.icon(
                onPressed: _isProcessing
                    ? null
                    : () => _pickAndDetect(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose photo'),
              ),
              OutlinedButton.icon(
                onPressed: _isProcessing
                    ? null
                    : () => _pickAndDetect(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Take photo'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: Colors.black87,
                child: SizedBox(
                  height: 300,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(File(_imagePath!), fit: BoxFit.contain),
                      if (_imageSize case final imageSize?)
                        CustomPaint(
                          painter: _FaceBoundsPainter(
                            imageSize: imageSize,
                            faces: _faces,
                          ),
                        ),
                      if (_isProcessing)
                        const Center(child: CircularProgressIndicator()),
                    ],
                  ),
                ),
              ),
            ),
          if (_errorMessage case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (!_isProcessing && _imageSize != null) ...[
            const SizedBox(height: 16),
            Text(
              _faces.isEmpty
                  ? 'No faces found.'
                  : 'Found ${_faces.length} '
                        '${_faces.length == 1 ? 'face' : 'faces'}.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (var index = 0; index < _faces.length; index++)
              _FaceDetailsCard(face: _faces[index], imagePath: _imagePath!),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What happens?',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '1. Pick an image with image_picker.\n'
                    '2. Pass its path to ML Kit FaceDetector.\n'
                    '3. Read each face bounding box and optional '
                    'classification values.\n'
                    '4. Draw the boxes over the original image.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaceDetailsCard extends StatelessWidget {
  const _FaceDetailsCard({required this.face, required this.imagePath});

  final Face face;
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final bounds = face.boundingBox;
    final smileProbability = face.smilingProbability;

    return Card(
      child: ListTile(
        leading: _FaceThumbnail(imagePath: imagePath, face: face),
        title: Text(
          'Box: x ${bounds.left.toInt()}, y ${bounds.top.toInt()}, '
          '${bounds.width.toInt()} × ${bounds.height.toInt()}',
        ),
        subtitle: Text(
          smileProbability == null
              ? 'Smile estimate: unavailable'
              : 'Smile estimate: ${(smileProbability * 100).round()}%',
        ),
      ),
    );
  }
}

class _FaceThumbnail extends StatefulWidget {
  const _FaceThumbnail({required this.imagePath, required this.face});

  final String imagePath;
  final Face face;

  @override
  State<_FaceThumbnail> createState() => _FaceThumbnailState();
}

class _FaceThumbnailState extends State<_FaceThumbnail> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    unawaited(_loadThumbnail());
  }

  @override
  void didUpdateWidget(covariant _FaceThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.face.boundingBox != widget.face.boundingBox) {
      _bytes = null;
      unawaited(_loadThumbnail());
    }
  }

  Future<void> _loadThumbnail() async {
    try {
      final sourceBytes = await File(widget.imagePath).readAsBytes();
      final decoded = img.decodeImage(sourceBytes);
      if (decoded == null) return;
      final oriented = img.bakeOrientation(decoded);
      final bounds = widget.face.boundingBox;
      final left = bounds.left.floor().clamp(0, oriented.width - 1).toInt();
      final top = bounds.top.floor().clamp(0, oriented.height - 1).toInt();
      final right = bounds.right.ceil().clamp(left + 1, oriented.width).toInt();
      final bottom = bounds.bottom
          .ceil()
          .clamp(top + 1, oriented.height)
          .toInt();
      final crop = img.copyCrop(
        oriented,
        x: left,
        y: top,
        width: right - left,
        height: bottom - top,
      );
      if (!mounted) return;
      setState(() {
        _bytes = Uint8List.fromList(img.encodeJpg(crop, quality: 82));
      });
    } on Exception catch (error, stackTrace) {
      debugPrint('Could not create face thumbnail: $error\n$stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    return CircleAvatar(
      backgroundImage: bytes == null ? null : MemoryImage(bytes),
      child: bytes == null ? const Icon(Icons.person_outline) : null,
    );
  }
}

class _FaceBoundsPainter extends CustomPainter {
  const _FaceBoundsPainter({required this.imageSize, required this.faces});

  final Size imageSize;
  final List<Face> faces;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / imageSize.width,
      size.height / imageSize.height,
    );
    final drawnImageSize = Size(
      imageSize.width * scale,
      imageSize.height * scale,
    );
    final offset = Offset(
      (size.width - drawnImageSize.width) / 2,
      (size.height - drawnImageSize.height) / 2,
    );
    final paint = Paint()
      ..color = Colors.lightGreenAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (final face in faces) {
      final bounds = face.boundingBox;
      canvas.drawRect(
        Rect.fromLTRB(
          offset.dx + bounds.left * scale,
          offset.dy + bounds.top * scale,
          offset.dx + bounds.right * scale,
          offset.dy + bounds.bottom * scale,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_FaceBoundsPainter oldDelegate) =>
      oldDelegate.imageSize != imageSize || oldDelegate.faces != faces;
}
