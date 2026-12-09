import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceQrSession {
  final String sessionId;
  final String qrData;
  final String courseCode;
  final DateTime expiresAt;

  const AttendanceQrSession({
    required this.sessionId,
    required this.qrData,
    required this.courseCode,
    required this.expiresAt,
  });
}

class AttendanceQrService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static final Random _random = Random.secure();

  // MEMBUAT SESI PRESENSI
  static Future<AttendanceQrSession> createSession({
    required String courseCode,
    required String courseName,
    required String lecturerId,
    required String lecturerName,
  }) async {
    final ref = _db.collection('attendance_sessions').doc();

    final token = List.generate(
      32,
          (_) => _random.nextInt(16).toRadixString(16),
    ).join();

    final expiresAt = DateTime.now().add(
      const Duration(minutes: 5),
    );

    await ref.set({
      'courseCode': courseCode,
      'courseName': courseName,
      'lecturerId': lecturerId,
      'lecturerName': lecturerName,
      'token': token,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
    });

    final qrData = jsonEncode({
      'sessionId': ref.id,
      'token': token,
      'courseCode': courseCode,
    });

    return AttendanceQrSession(
      sessionId: ref.id,
      qrData: qrData,
      courseCode: courseCode,
      expiresAt: expiresAt,
    );
  } // <-- INI YANG HILANG di kode Anda

  // MEMVALIDASI QR DAN MENYIMPAN PRESENSI
  static Future<bool> recordAttendance({
    required String qrData,
    required String studentName,
    required String studentNim,
    required String expectedCourseCode,
  }) async {
    final Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(qrData) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('QR Code tidak valid.');
    }

    final sessionId = decoded['sessionId']?.toString();
    final token = decoded['token']?.toString();
    final courseCode = decoded['courseCode']?.toString();

    if (sessionId == null ||
        token == null ||
        courseCode != expectedCourseCode) {
      throw Exception('QR tidak sesuai dengan mata kuliah.');
    }

    final sessionRef =
    _db.collection('attendance_sessions').doc(sessionId);

    final recordRef = _db
        .collection('attendance_records')
        .doc('${sessionId}_$studentNim');

    return _db.runTransaction<bool>((transaction) async {
      final sessionSnapshot = await transaction.get(sessionRef);

      if (!sessionSnapshot.exists) {
        throw Exception('Sesi presensi tidak ditemukan.');
      }

      final session = sessionSnapshot.data()!;

      final expiresAt = (session['expiresAt'] as Timestamp).toDate();

      if (session['active'] != true) {
        throw Exception('Sesi presensi sudah ditutup.');
      }

      if (DateTime.now().isAfter(expiresAt)) {
        throw Exception('QR Code sudah kedaluwarsa.');
      }

      if (session['token'] != token ||
          session['courseCode'] != courseCode) {
        throw Exception('QR Code tidak valid.');
      }

      final existing = await transaction.get(recordRef);

      if (existing.exists) {
        throw Exception('Kamu sudah melakukan presensi.');
      }

      transaction.set(recordRef, {
        'sessionId': sessionId,
        'courseCode': courseCode,
        'studentName': studentName,
        'studentNim': studentNim,
        'status': 'hadir',
        'checkedAt': FieldValue.serverTimestamp(),
      });

      return true;
    });
  }

  // MENGAKHIRI SESI PRESENSI
  static Future<void> closeSession(String sessionId) async {
    await _db.collection('attendance_sessions').doc(sessionId).update({
      'active': false,
      'closedAt': FieldValue.serverTimestamp(),
    });
  }

  // MENGAMBIL DAFTAR MAHASISWA YANG HADIR
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchAttendance(
      String sessionId) {
    return _db
        .collection('attendance_records')
        .where('sessionId', isEqualTo: sessionId)
        .snapshots();
  }
}