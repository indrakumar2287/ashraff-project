# Face Detection Module

This document describes how the app's Android face-detection module is
assembled, where each part belongs, and what its main functions do.

The module detects face locations in a selected or captured image using Google
ML Kit. It displays face rectangles and optional smile probabilities. This is
face **detection**, not identity recognition: it does not determine a person's
name or match against known people. Image processing is performed on-device.

## Files and responsibilities

| File | Responsibility |
| --- | --- |
| `pubspec.yaml` | Declare the ML Kit and camera package dependencies. |
| `lib/screens/face_detection/face_detection_screen.dart` | Pick an image, process it, show results, and draw boxes. |
| `lib/screens/face_detection/live_face_detection_screen.dart` | Stream Android camera frames to ML Kit and draw live face boxes. |
| `lib/route_names.dart` | Define the screen's named route. |
| `lib/main.dart` | Register the named route with GetX. |
| `lib/screens/home_screen.dart` | Add a tile that opens the route. |
| `android/app/src/main/AndroidManifest.xml` | Declare camera permission for taking a photo. |

`image_picker` is already a dependency in this project and is reused here.

## 1. Dependency

In the `dependencies` section of `pubspec.yaml`, add:

```yaml
camera: ^0.12.0+2
google_mlkit_face_detection: ^0.13.1
image: ^4.10.0
```

Resolve and lock the package:

```sh
flutter pub get
```

## 2. Screen and detection flow

Create `lib/screens/face_detection/face_detection_screen.dart`. It imports
Flutter UI, `image_picker`, and
`google_mlkit_face_detection/google_mlkit_face_detection.dart`.

### Detector setup

The screen owns one detector instance. Classification is enabled to get values
such as smile probability; landmarks are enabled for additional face feature
data if needed.

```dart
final FaceDetector _faceDetector = FaceDetector(
  options: FaceDetectorOptions(
    enableClassification: true,
    enableLandmarks: true,
  ),
);
```

Close the native detector when the screen is removed:

```dart
@override
void dispose() {
  unawaited(_faceDetector.close());
  super.dispose();
}
```

### `_pickAndDetect`

This function takes an `ImageSource` (`gallery` or `camera`). It asks
`ImagePicker` for an image, reads its pixel dimensions, calls ML Kit, and
updates the UI with the returned faces. A cancelled picker returns `null`, so
no state change is needed.

```dart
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
```

The image dimensions are needed because the detector returns bounding boxes in
image pixels, while the image is scaled to fit the screen. `_isProcessing`
disables the action buttons and displays a progress indicator. The `mounted`
checks prevent updating widget state after navigation away.

### UI build function

`build` constructs a `Scaffold` with:

* buttons that call `_pickAndDetect(ImageSource.gallery)` and
  `_pickAndDetect(ImageSource.camera)`;
* an `Image.file` preview and a `CustomPaint` overlay;
* the number of detected faces and one `_FaceDetailsCard` per face;
* a progress indicator or an error message when applicable.

The face list is shown after successful processing:

```dart
for (var index = 0; index < _faces.length; index++)
  _FaceDetailsCard(face: _faces[index], imagePath: _imagePath!),
```

### `_FaceDetailsCard`

This widget displays one result. `Face.boundingBox` contains the rectangle in
source-image coordinates. `smilingProbability` is nullable, so the UI must
show an unavailable state if ML Kit has no estimate. Its `_FaceThumbnail`
loads the selected photo, applies EXIF orientation, and crops the face bounds;
it falls back to a person icon if the crop cannot be decoded.

```dart
final bounds = face.boundingBox;
final smileProbability = face.smilingProbability;

leading: _FaceThumbnail(imagePath: imagePath, face: face),

Text(
  'Box: x ${bounds.left.toInt()}, y ${bounds.top.toInt()}, '
  '${bounds.width.toInt()} × ${bounds.height.toInt()}',
);

Text(
  smileProbability == null
      ? 'Smile estimate: unavailable'
      : 'Smile estimate: ${(smileProbability * 100).round()}%',
);
```

The thumbnail crop uses the same detector coordinates as the large-image
overlay:

```dart
final oriented = img.bakeOrientation(decoded);
final crop = img.copyCrop(
  oriented,
  x: left,
  y: top,
  width: right - left,
  height: bottom - top,
);
```

### `_FaceBoundsPainter`

The painter converts each detector rectangle from image coordinates into
display coordinates. It uses the same `BoxFit.contain` scale and centered
offset as the image preview.

```dart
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
```

`shouldRepaint` returns true when the source image size or detected face list
changes, causing the overlay to redraw.

## 3. Live camera detection

The live view is a separate screen in
`lib/screens/face_detection/live_face_detection_screen.dart`. It uses the
`camera` package to stream frames directly to the same ML Kit face detector.
It prefers the front camera and falls back to the first available camera.

### Camera initialization

`_initializeCamera` gets available cameras, creates a medium-resolution camera
controller, disables audio, requests NV21 frames, initializes the controller,
then starts the image stream:

```dart
final controller = CameraController(
  camera,
  ResolutionPreset.medium,
  enableAudio: false,
  imageFormatGroup: ImageFormatGroup.nv21,
);
await controller.initialize();
await controller.startImageStream(_onCameraImage);
```

The platform camera plugin prompts for camera permission at runtime. The
Android manifest already needs this permission:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

### Convert each camera frame

`_inputImageFromCameraImage` adapts each `CameraImage` to ML Kit's byte-based
`InputImage`. The screen requests NV21 so Android supplies a single image plane.
The metadata must include frame dimensions, image format, row stride, and the
rotation derived from the sensor orientation and current device orientation.
For a front camera, add the current device angle to the sensor angle; for a
back camera, subtract it. Normalize to an ML Kit rotation:

```dart
final rotationDegrees =
    camera.lensDirection == CameraLensDirection.front
    ? (sensorOrientation + deviceDegrees) % 360
    : (sensorOrientation - deviceDegrees + 360) % 360;
final rotation = InputImageRotationValue.fromRawValue(rotationDegrees);
```

```dart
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
```

If a device does not return NV21 or the expected single plane, the screen
shows an unsupported-format message instead of feeding malformed data to ML
Kit.

### Process frames without queuing them

`_onCameraImage` ignores a new frame while the previous detection is running.
This keeps slow inference from creating an ever-growing queue of stale frames.
`_detectFaces` passes each accepted `InputImage` to
`_faceDetector.processImage`, then updates the face list, frame size, and
rotation used by the preview overlay.

```dart
if (_isProcessingFrame) return;
final inputImage = _inputImageFromCameraImage(cameraImage);
if (inputImage == null) return;

_isProcessingFrame = true;
_activeDetection = _detectFaces(inputImage);
```

`_LiveFacePainter` transforms the returned image-coordinate rectangles to the
preview size, compensating for rotation and front-camera mirroring. The screen
also pauses the image stream when the app leaves the foreground, resumes it
when the app returns, and disposes the controller and detector when closed.

## 4. Route registration

Add both paths to `lib/route_names.dart`:

```dart
static String faceDetection = '/face-detection';
static String liveFaceDetection = '/face-detection/live';
```

Import both screens in `lib/main.dart`:

```dart
import 'package:shopping_app/screens/face_detection/face_detection_screen.dart';
import 'package:shopping_app/screens/face_detection/live_face_detection_screen.dart';
```

Register both pages in the `GetMaterialApp.getPages` list:

```dart
GetPage(
  name: RouteNames.faceDetection,
  page: () => const FaceDetectionScreen(),
),
GetPage(
  name: RouteNames.liveFaceDetection,
  page: () => const LiveFaceDetectionScreen(),
),
```

The existing photo screen opens the live view with a button:

```dart
FilledButton.icon(
  onPressed: () => Get.toNamed(RouteNames.liveFaceDetection),
  icon: const Icon(Icons.videocam_outlined),
  label: const Text('Live camera'),
),
```

## 5. Home screen entry

Add an `_HomeModule` to `HomeScreen._modules` in
`lib/screens/home_screen.dart`:

```dart
_HomeModule(
  title: 'Face Detection',
  description: 'Find faces in a photo',
  icon: Icons.face_retouching_natural,
  color: Colors.teal,
  route: RouteNames.faceDetection,
),
```

The existing module grid navigates with `Get.toNamed(module.route)`. Its Face
Detection tile opens the photo screen; the **Live camera** action there opens
the second route.

## 6. Android permission

`android/app/src/main/AndroidManifest.xml` already contains:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

Keep that permission for both live camera streaming and still-photo capture.
The gallery option uses the system image picker.

## 7. Run and verify

From the project root:

```sh
flutter pub get
dart format lib/screens/face_detection/face_detection_screen.dart
dart format lib/screens/face_detection/live_face_detection_screen.dart
flutter analyze lib/screens/face_detection
flutter run
```

Open **Face Detection**, test both photo sources, and then tap **Live camera**.
On an Android device with a camera, verify that face boxes and the count update
while moving in and out of frame. A photo without faces should show
`No faces found.`
