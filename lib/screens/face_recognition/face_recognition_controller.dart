import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FaceRecognitionMode { registration, attendance }

class FaceAttendanceLog {
  const FaceAttendanceLog({
    required this.personId,
    required this.name,
    required this.markedAt,
  });

  final String personId;
  final String name;
  final DateTime markedAt;

  Map<String, Object> toJson() => {
    'personId': personId,
    'name': name,
    'markedAt': markedAt.toIso8601String(),
  };

  factory FaceAttendanceLog.fromJson(Map<dynamic, dynamic> json) {
    final personId = json['personId'];
    final name = json['name'];
    final markedAt = json['markedAt'];
    if (personId is! String || name is! String || markedAt is! String) {
      throw const FormatException('Invalid face attendance log entry.');
    }

    return FaceAttendanceLog(
      personId: personId,
      name: name,
      markedAt: DateTime.parse(markedAt),
    );
  }
}

class FaceRecognitionController extends GetxController {
  final mode = FaceRecognitionMode.registration.obs;
  final attendedPersonIds = <String>{}.obs;
  final pendingAttendanceIds = <String>{}.obs;
  final attendanceLogs = <FaceAttendanceLog>[].obs;
  final attendanceReady = false.obs;

  Future<void>? _attendanceLoad;
  String? _loadedAttendanceKey;

  Future<void> loadAttendance() {
    final key = _attendanceKey();
    if (_loadedAttendanceKey == key) return Future<void>.value();
    return _attendanceLoad ??= _loadAttendance(key).whenComplete(() {
      _attendanceLoad = null;
    });
  }

  Future<void> _loadAttendance(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final legacyIds = preferences.getStringList(key) ?? const [];
    final encodedLogs = preferences.getString(_attendanceLogKey(key));
    final logs = <FaceAttendanceLog>[];
    if (encodedLogs != null) {
      final decodedLogs = jsonDecode(encodedLogs);
      if (decodedLogs is! List) {
        throw const FormatException('Invalid face attendance log data.');
      }
      for (final entry in decodedLogs) {
        if (entry is! Map) {
          throw const FormatException('Invalid face attendance log entry.');
        }
        logs.add(FaceAttendanceLog.fromJson(entry));
      }
    }
    logs.sort((first, second) => second.markedAt.compareTo(first.markedAt));
    attendanceLogs.assignAll(logs);
    attendedPersonIds.assignAll({
      ...legacyIds,
      ...logs.map((entry) => entry.personId),
    });
    _loadedAttendanceKey = key;
    attendanceReady.value = true;
  }

  bool isAttendanceMarked(String personId) {
    return attendedPersonIds.contains(personId);
  }

  Future<bool> markAttendance(String personId, String name) async {
    await loadAttendance();
    if (isAttendanceMarked(personId) ||
        pendingAttendanceIds.contains(personId)) {
      return false;
    }

    pendingAttendanceIds.add(personId);
    try {
      final entry = FaceAttendanceLog(
        personId: personId,
        name: name,
        markedAt: DateTime.now(),
      );
      final updatedLogs = [...attendanceLogs, entry]
        ..sort((first, second) => second.markedAt.compareTo(first.markedAt));
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _attendanceLogKey(_attendanceKey()),
        jsonEncode(updatedLogs.map((entry) => entry.toJson()).toList()),
      );
      if (!saved) {
        throw Exception('Could not save the attendance log on this device.');
      }

      attendanceLogs.assignAll(updatedLogs);
      attendedPersonIds.add(personId);
      return true;
    } finally {
      pendingAttendanceIds.remove(personId);
    }
  }

  String _attendanceLogKey(String attendanceKey) => '${attendanceKey}_logs';

  String _attendanceKey() {
    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    return 'face_attendance_$date';
  }
}
