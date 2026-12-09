
import 'dart:typed_data';

import '../models/techfiy_course_meta.dart';
import 'curriculum_data.dart';

// =====================================================
// STATUS PRESENSI
// =====================================================

enum AttendanceStatus {
  hadir,
  izin,
  sakit,
  alpha,
}

// =====================================================
// DATA MAHASISWA
// =====================================================

class LecturerStudent {
  final String id;
  final String name;
  final String nim;
  final int attendancePercent;
  final int avgScore;

  const LecturerStudent({
    required this.id,
    required this.name,
    required this.nim,
    required this.attendancePercent,
    required this.avgScore,
  });
}

// =====================================================
// DATA KELAS
// =====================================================

class LecturerClass {
  final TechfiyCourseMeta meta;
  final CurriculumCourse course;
  final List<LecturerStudent> students;

  // Status presensi mahasiswa
  final Map<String, AttendanceStatus> currentSession = {};

  LecturerClass({
    required this.meta,
    required this.course,
    required this.students,
  }) {
    for (final student in students) {
      currentSession[student.id] = AttendanceStatus.hadir;
    }
  }

  String get code => meta.code;

  int get averageAttendance {
    if (students.isEmpty) return 0;

    final total = students.fold<int>(
      0,
          (sum, student) => sum + student.attendancePercent,
    );

    return (total / students.length).round();
  }
}

// =====================================================
// DATA PENGUMPULAN TUGAS
// =====================================================

class LecturerSubmission {
  final String id;
  final String studentName;
  final String nim;
  final String courseCode;

  final String assignmentTitleId;
  final String assignmentTitleEn;

  final String submittedLabel;
  final String note;

  // File tugas mahasiswa
  String? fileName;
  Uint8List? fileBytes;
  String? fileUrl;
  int? fileSizeBytes;

  // Nilai dan umpan balik dosen
  int? score;
  String? feedback;

  LecturerSubmission({
    required this.id,
    required this.studentName,
    required this.nim,
    required this.courseCode,
    required this.assignmentTitleId,
    required this.assignmentTitleEn,
    required this.submittedLabel,
    required this.note,
    this.fileName,
    this.fileBytes,
    this.fileUrl,
    this.fileSizeBytes,
    this.score,
    this.feedback,
  });

  // Status penilaian
  bool get isGraded => score != null;

  // Memeriksa apakah file tersedia
  bool get hasFile {
    return fileName != null &&
        fileName!.isNotEmpty &&
        (fileBytes != null || fileUrl != null);
  }

  // Ukuran file
  int get fileSize {
    return fileSizeBytes ?? fileBytes?.length ?? 0;
  }

  // Format ukuran file
  String get formattedFileSize {
    final size = fileSize;

    if (size >= 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    }

    if (size >= 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    }

    return '$size bytes';
  }
}

// =====================================================
// DATA UTAMA DOSEN
// =====================================================

class LecturerData {
  LecturerData._();

  // ---------------------------------------------------
  // DAFTAR MAHASISWA
  // ---------------------------------------------------

  static const List<LecturerStudent> _pool = [
    LecturerStudent(id: 's1', name: 'Fatma Aulia Dewi', nim: '25050974148', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's2', name: 'Alimiana Rizka Pratama', nim: '25050974149', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's3', name: 'Nadya Syafira Aulia', nim: '25050974150', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's4', name: 'Shofia Nida Al Haq', nim: '25050974151', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's5', name: 'Moch. Arya Bima Ardiansyah', nim: '25050974152', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's6', name: 'Arya Bagus Pradana Airlangga Putra', nim: '25050974153', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's7', name: 'Muhammad Rofiqul Ahsan', nim: '25050974154', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's8', name: 'Muhammad Zain Ubaidillah', nim: '25050974155', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's9', name: "Nelviani Bergita Palindung Rampa'", nim: '25050974156', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's10', name: "Abdul Jabar Alma'sum", nim: '25050974157', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's11', name: 'David Fidan Alyyulhaq', nim: '25050974158', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's12', name: 'Searcholino Damai Masbareta', nim: '25050974159', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's13', name: 'Muhammad Alfan Fuadi', nim: '25050974160', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's14', name: 'Sehan Anggara Putra', nim: '25050974161', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's15', name: 'Muhammad Hisyam Kurniawan', nim: '25050974162', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's16', name: 'Permata Ayu Ramadhina', nim: '25050974163', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's17', name: 'Farel Surya Putera Rajbani', nim: '25050974164', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's18', name: 'Muhammad Yardan Nobel Wiryawan', nim: '25050974165', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's19', name: 'Shendy Afrian Putra Yunior', nim: '25050974166', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's20', name: 'Naufal Arrizqi', nim: '25050974167', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's21', name: 'Ralfky Ardan', nim: '25050974168', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's22', name: 'Andreas Rezeki W. Manik', nim: '25050974169', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's23', name: 'Muhammad Faiz Akbar', nim: '25050974170', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's24', name: 'Moh Rizki Fatkhurrohman', nim: '25050974171', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's25', name: 'Nata Bagus Irawan', nim: '25050974172', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's26', name: 'Adinata Fardan', nim: '25050974173', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's27', name: 'Kalingga Jastin Quintino', nim: '25050974174', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's28', name: 'Fenisa Tri Andini', nim: '25050974175', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's29', name: 'Zayyaan Humam Hibatullah', nim: '25050974176', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's30', name: 'Muhammad Aditya Zia Zulfa', nim: '25050974177', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's31', name: 'Andrean Bagus Widyatmoko', nim: '25050974178', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's32', name: 'Alifah Kusumaningtyas Primastuti', nim: '25050974179', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's33', name: 'Cinta Maulid Candra Diningrat', nim: '25050974180', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's34', name: 'Arina Sabilal Khusna', nim: '25050974181', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's35', name: 'Reivan Rasyid Mulyadi', nim: '25050974182', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's36', name: 'Faraj Eugene Leander', nim: '25050974183', attendancePercent: 100, avgScore: 0),
    LecturerStudent(id: 's37', name: 'Anugerah Dwi Saputra Wibisono', nim: '25050974184', attendancePercent: 100, avgScore: 0),
  ];

  // Total mahasiswa unik
  static int get totalStudents => _pool.length;

  // ---------------------------------------------------
  // DAFTAR KELAS
  // ---------------------------------------------------

  static final List<LecturerClass> classes = _buildClasses();

  static List<LecturerClass> _buildClasses() {
    const taughtCodes = [
      'PTI-201',
      'PTI-204',
      'PTI-302',
    ];

    final result = <LecturerClass>[];

    for (final code in taughtCodes) {
      final meta = TechfiyCourseMeta.defaultCourses.firstWhere(
            (m) => m.code == code,
      );

      final course = CurriculumRepository.courses.firstWhere(
            (c) => c.code == code,
      );

      result.add(
        LecturerClass(
          meta: meta,
          course: course,
          students: List<LecturerStudent>.of(_pool),
        ),
      );
    }

    return result;
  }

  // ---------------------------------------------------
  // PENGUMPULAN TUGAS MAHASISWA
  // ---------------------------------------------------

  static final List<LecturerSubmission> submissions = [];

  // Menerima tugas dari mahasiswa
  static void addSubmission({
    required String studentName,
    required String nim,
    required String courseCode,
    required String assignmentTitleId,
    required String assignmentTitleEn,
    required String note,
    required String fileName,
    required Uint8List fileBytes,
    String? fileUrl,
  }) {
    final now = DateTime.now();

    // Cegah pengumpulan kosong
    if (fileBytes.isEmpty) {
      throw ArgumentError('File tugas tidak boleh kosong.');
    }

    // Cegah nama file kosong
    if (fileName.trim().isEmpty) {
      throw ArgumentError('Nama file tidak boleh kosong.');
    }

    // Cegah pengumpulan file lebih dari 10 MB
    if (fileBytes.length > 10 * 1024 * 1024) {
      throw ArgumentError('Ukuran file maksimal 10 MB.');
    }

    final submission = LecturerSubmission(
      id: 'sub_${now.microsecondsSinceEpoch}',
      studentName: studentName,
      nim: nim,
      courseCode: courseCode,
      assignmentTitleId: assignmentTitleId,
      assignmentTitleEn: assignmentTitleEn,
      submittedLabel:
      'Hari ini, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      note: note,
      fileName: fileName,
      fileBytes: fileBytes,
      fileUrl: fileUrl,
      fileSizeBytes: fileBytes.length,
    );

    submissions.insert(0, submission);
  }

  // Mencari tugas berdasarkan ID
  static LecturerSubmission? getSubmission(String id) {
    for (final submission in submissions) {
      if (submission.id == id) {
        return submission;
      }
    }

    return null;
  }

  // Menghapus tugas
  static void removeSubmission(String id) {
    submissions.removeWhere(
          (submission) => submission.id == id,
    );
  }

  // Menghitung jumlah tugas belum dinilai
  static int get pendingSubmissions {
    return submissions.where((s) => !s.isGraded).length;
  }

  // Menghitung jumlah tugas sudah dinilai
  static int get gradedSubmissions {
    return submissions.where((s) => s.isGraded).length;
  }

  // ---------------------------------------------------
  // BAB TAMBAHAN DOSEN
  // ---------------------------------------------------

  static final Map<String, List<String>> addedChapters = {};

  // Status publikasi bab
  static final Map<String, bool> publishedChapters = {};

  // ---------------------------------------------------
  // PROFIL DOSEN
  // ---------------------------------------------------

  static final LecturerProfileData profile = LecturerProfileData();
}

// =====================================================
// PROFIL DOSEN
// =====================================================

class LecturerProfileData {
  String nidn = '0012038801';

  String email = 'alifahkusumma117@gmail.com';

  String phone = '0812-3456-7890';

  String department = 'Pendidikan Teknologi Informasi';

  String expertise =
      'Pemrograman, Basis Data, Rekayasa Perangkat Lunak';

  String bio =
      'Dosen pengampu mata kuliah pemrograman dan sistem informasi. '
      'Tertarik pada pembelajaran berbasis proyek.';

  int avatarIndex = 0;
}
