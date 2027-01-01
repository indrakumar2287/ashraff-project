# Face Recognition Module

This document describes the separate face-registration and face-recognition
module. It uses on-device face embeddings to compare a captured or selected
face with locally registered samples. It is separate from
[`face-detection-module.md`](./face-detection-module.md), which only locates
faces and reports face features.

## Files and responsibilities

| File | Responsibility |
| --- | --- |
| `pubspec.yaml` | Add the on-device `face_verification` engine. |
| `lib/screens/face_recognition/face_recognition_controller.dart` | Manage registration/attendance mode and once-per-day local attendance records with GetX. |
| `lib/screens/face_recognition/face_recognition_screen.dart` | Register samples, annotate live frames, retain profile photos, and present attendance confirmation. |
| `lib/route_names.dart` | Define the face-recognition route. |
| `lib/services/app_pages.dart` | Register the screen with GetX. |
| `lib/screens/home_screen.dart` | Add the Face Recognition home tile. |
| `android/app/src/main/AndroidManifest.xml` | Existing camera permission supports camera registration and checks. |

## Dependency and matching flow

`face_verification` provides a bundled FaceNet embedding model and ML Kit face
detection. The app targets the dependency version compatible with its current
Dart SDK; its ML Kit dependency resolves to `google_mlkit_face_detection`
`0.13.2`.

The flow is:

1. ML Kit checks that an input image contains exactly one face for registration.
2. The model converts the face crop into an embedding vector.
3. The embedding is saved locally in the package's SQLite database, keyed by a
   generated person ID and a unique sample ID.
4. Verification embeds each detected face in a live frame, compares it with
   registered vectors using cosine similarity, and returns a matching person ID
   when the score meets the configured `0.70` threshold.

Registering multiple photos under the same name stores additional samples for
that person and can make comparisons more tolerant of pose and lighting. The
screen reuses an existing person ID when the registered display name matches
case-insensitively; otherwise it creates a new local ID.

## Screen functions

### `_initializeRecognition`

Initializes the on-device model and loads registered records. The package is a
singleton, so reopening the screen reuses its initialized model and database.
The screen also catches TFLite's `ArgumentError` separately so a missing native
runtime is reported with a reinstall hint rather than becoming an uncaught
Flutter exception.

```dart
await _faceVerification.init(numThreads: 2);
await _controller.loadAttendance();
_isReady = true;
await _refreshRegisteredFaces();
```

### `_refreshRegisteredFaces`

Reads local face records and creates the ID-to-display-name map shown in the
registered-students list and live-camera labels.

### `_pickAndRegister`

Requires a display name, then opens the system camera or gallery. It registers
the selected image as another sample for that person. The recognition package
rejects images with no face or multiple faces.

```dart
final image = await _imagePicker.pickImage(source: source);
if (image == null) return;

await _faceVerification.registerFromImagePath(
  id: _personIdFor(name),
  imagePath: image.path,
  imageId: 'sample_${DateTime.now().microsecondsSinceEpoch}',
  name: name,
);
```

### Live registration and attendance

The screen switches between **Registration** and **Attendance** using a
GetX-managed mode. Registration offers camera, gallery, and full-screen live
registration. During live registration, a single unrecognized face pauses the
stream and prompts for a name; submitting the name registers the current frame.
A recognized face shows its registered name instead of the registration
prompt. Attendance offers only the full-screen live camera. Only registered
matches are shown. **I'm in** confirms a student's attendance; confirmation is
stored locally for the current calendar day, and the card changes to
**Attendance already confirmed** rather than offering the button again.
Each confirmation also stores the student's name and local date/time in
today's attendance log, shown in the Attendance section.

### `_openLiveCamera`, `_initializeLiveCamera`, and `_recognizeLiveFrame`

`_openLiveCamera` starts an Android NV21 image stream from the front camera,
falling back to another available camera. `_recognizeLiveFrame` converts and
rotates each sampled frame, asks the package to identify faces and render
bounding boxes/names, then displays the annotated frame over the full-screen
preview.

```dart
final result = await _faceVerification
    .identifyAllUsersFromImagePathWithBoundingBoxes(
  imagePath: sourcePath,
  outputPath: outputPath,
  threshold: 0.70,
);
setState(() {
  _liveAnnotatedImageBytes = result.annotatedImageBytes;
  _liveFaceCount = result.detectedFaceCount;
});
```

### Registered profile photos

After an embedding is registered, `_saveRegisteredPhoto` copies its source
photo into the app's support directory. `_refreshRegisteredFaces` restores
those local paths and the registered-faces list shows each person's photo.
Removing a registered person also removes the associated profile image.

```dart
await _faceVerification.registerFromImagePath(
  id: personId,
  imagePath: image.path,
  imageId: 'sample_${DateTime.now().microsecondsSinceEpoch}',
  name: name,
);
await _saveRegisteredPhoto(image.path, personId);
```

### `_deleteRegisteredFace`

Confirms the action and removes all local samples for the selected person.

### Lifecycle and resource functions

`didChangeAppLifecycleState` releases the camera when the app leaves the
foreground and reopens it when the live-preview panel is still active.
`_disposeCamera` releases the camera controller, and `dispose` removes the
observer and text controller.

## Privacy and accuracy

Recognition and matching run on-device; the module does not upload face images
or embeddings. The package stores embedding vectors in an app-local SQLite
database, and profile photos are copied to the app support directory; neither
store is encrypted by this module. Face matching can produce false matches or
misses, and this screen does not perform liveness checks. Do not use it as the
sole basis for authentication, access control, or other high-impact decisions.
Register and compare faces only with appropriate permission.

## Platform permissions

Android already declares `android.permission.CAMERA`. The registration camera
and gallery actions use the system image picker.

## Android native runtime packaging

`tflite_flutter` loads `libtensorflowlite_jni.so` with Dart FFI. Android must
extract that native library so FFI can open it by name. The app enables the
legacy JNI packaging option in `android/app/build.gradle.kts`:

```kotlin
packaging {
    jniLibs {
        useLegacyPackaging = true
    }
}
```

After adding or changing native dependencies, do a full rebuild and reinstall;
a hot reload cannot replace native libraries already installed on the device:

```sh
flutter clean
flutter pub get
flutter run
```

## Run and verify

From the project root:

```sh
flutter pub get
dart format lib/screens/face_recognition/face_recognition_screen.dart
flutter analyze lib/screens/face_recognition lib/services/app_pages.dart lib/route_names.dart lib/screens/home_screen.dart
```

Open **Face Recognition**, register a clearly visible single face from the
camera and/or gallery, then test recognition with a gallery image, a camera
photo, and the live camera preview. Remove a registration from the
**Registered faces** list to clear its stored templates.
