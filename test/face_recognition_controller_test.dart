import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_app/screens/face_recognition/face_recognition_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'attendance confirmations persist timestamped daily log entries',
    () async {
      final controller = FaceRecognitionController();
      await controller.loadAttendance();
      final confirmedAt = DateTime.now();

      expect(await controller.markAttendance('student_1', 'Indra'), isTrue);
      expect(await controller.markAttendance('student_1', 'Indra'), isFalse);
      expect(controller.attendanceLogs, hasLength(1));

      final entry = controller.attendanceLogs.single;
      expect(entry.personId, 'student_1');
      expect(entry.name, 'Indra');
      expect(
        entry.markedAt.isAfter(
          confirmedAt.subtract(const Duration(seconds: 1)),
        ),
        isTrue,
      );

      final restoredController = FaceRecognitionController();
      await restoredController.loadAttendance();
      expect(restoredController.isAttendanceMarked('student_1'), isTrue);
      expect(restoredController.attendanceLogs.single.name, 'Indra');
      expect(restoredController.attendanceLogs.single.markedAt, entry.markedAt);
    },
  );
}
