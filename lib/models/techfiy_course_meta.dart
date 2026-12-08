class TechfiyCourseMeta {
  final String code;
  final String nameId;
  final String nameEn;
  final String lecturer;
  final int sks;
  final String dayId;
  final String dayEn;
  final String timeRange;
  final String roomId;
  final String roomEn;
  final int attended;
  final int totalSessions;
  final int sick;
  final int permit;
  final int alpha;
  final String statusId;
  final String statusEn;
  final String tasksDone;

  const TechfiyCourseMeta({
    required this.code,
    required this.nameId,
    required this.nameEn,
    required this.lecturer,
    required this.sks,
    required this.dayId,
    required this.dayEn,
    required this.timeRange,
    required this.roomId,
    required this.roomEn,
    required this.attended,
    required this.totalSessions,
    required this.sick,
    required this.permit,
    required this.alpha,
    required this.statusId,
    required this.statusEn,
    required this.tasksDone,
  });

  static String _dayToEn(String dayId) {
    switch (dayId.trim().toLowerCase()) {
      case 'selasa':
        return 'Tuesday';
      case 'rabu':
        return 'Wednesday';
      case 'kamis':
        return 'Thursday';
      case 'jumat':
        return 'Friday';
      case 'sabtu':
        return 'Saturday';
      default:
        return 'Monday';
    }
  }

  factory TechfiyCourseMeta.fromFirestore(Map<String, dynamic> data) {
    final rawCode = (data['code'] ?? 'MK-000').toString().trim().toUpperCase();
    final code = rawCode.isNotEmpty ? rawCode : 'MK-000';

    final fallback = defaultCourses.firstWhere(
      (c) => c.code.toUpperCase() == code,
      orElse: () => const TechfiyCourseMeta(
        code: 'MK-000',
        nameId: 'Mata Kuliah',
        nameEn: 'Course',
        lecturer: 'Dosen Pengampu',
        sks: 3,
        dayId: 'Senin',
        dayEn: 'Monday',
        timeRange: '08:00 - 10:30',
        roomId: 'Ruang Kuliah',
        roomEn: 'Classroom',
        attended: 0,
        totalSessions: 14,
        sick: 0,
        permit: 0,
        alpha: 0,
        statusId: 'Terjadwal',
        statusEn: 'Scheduled',
        tasksDone: '0/0 tugas',
      ),
    );

    final titleId = (data['title'] ?? '').toString().trim();
    final titleEn = (data['titleEn'] ?? '').toString().trim();
    final lecturer = (data['lecturerName'] ?? '').toString().trim();
    final dayId = (data['day'] ?? '').toString().trim();
    final timeRange = (data['timeRange'] ?? '').toString().trim();
    final room = (data['room'] ?? '').toString().trim();

    final resolvedNameId = titleId.isNotEmpty ? titleId : fallback.nameId;
    final resolvedNameEn = titleEn.isNotEmpty
        ? titleEn
        : (resolvedNameId.toLowerCase() == fallback.nameId.toLowerCase()
              ? fallback.nameEn
              : resolvedNameId);

    final resolvedDayId = dayId.isNotEmpty ? dayId : fallback.dayId;
    final resolvedRoomId = room.isNotEmpty ? room : fallback.roomId;
    final resolvedRoomEn =
        resolvedRoomId.toLowerCase() == fallback.roomId.toLowerCase()
        ? fallback.roomEn
        : resolvedRoomId;

    return TechfiyCourseMeta(
      code: code,
      nameId: resolvedNameId,
      nameEn: resolvedNameEn,
      lecturer: lecturer.isNotEmpty ? lecturer : fallback.lecturer,
      sks: (data['sks'] as num?)?.toInt() ?? fallback.sks,
      dayId: resolvedDayId,
      dayEn: _dayToEn(resolvedDayId),
      timeRange: timeRange.isNotEmpty ? timeRange : fallback.timeRange,
      roomId: resolvedRoomId,
      roomEn: resolvedRoomEn,
      attended: fallback.attended,
      totalSessions: fallback.totalSessions,
      sick: fallback.sick,
      permit: fallback.permit,
      alpha: fallback.alpha,
      statusId: fallback.statusId,
      statusEn: fallback.statusEn,
      tasksDone: fallback.tasksDone,
    );
  }

  static const List<TechfiyCourseMeta> defaultCourses = [
    TechfiyCourseMeta(
      code: 'PTI-201',
      nameId: 'Pemrograman Berorientasi Objek',
      nameEn: 'Object-Oriented Programming',
      lecturer: 'Dr. Andi Saputra',
      sks: 3,
      dayId: 'Senin',
      dayEn: 'Monday',
      timeRange: '08:00 - 10:30',
      roomId: 'Lab Komputer A2 • Gedung Tekno',
      roomEn: 'Computer Lab A2 • Techno Bldg',
      attended: 13,
      totalSessions: 15,
      sick: 1,
      permit: 1,
      alpha: 0,
      statusId: 'Selesai',
      statusEn: 'Completed',
      tasksDone: '0/2 tugas',
    ),
    TechfiyCourseMeta(
      code: 'PTI-204',
      nameId: 'Basis Data',
      nameEn: 'Database Systems',
      lecturer: 'Ir. Rina Wijaya',
      sks: 3,
      dayId: 'Senin',
      dayEn: 'Monday',
      timeRange: '13:00 - 15:30',
      roomId: 'Ruang Kuliah B301',
      roomEn: 'Lecture Hall B301',
      attended: 13,
      totalSessions: 14,
      sick: 0,
      permit: 1,
      alpha: 0,
      statusId: 'Selesai',
      statusEn: 'Completed',
      tasksDone: '0/2 tugas',
    ),
    TechfiyCourseMeta(
      code: 'PTI-302',
      nameId: 'Pemrograman Web dan Perangkat Bergerak',
      nameEn: 'Web & Mobile Programming',
      lecturer: 'Budi Hartono, M.T.',
      sks: 3,
      dayId: 'Selasa',
      dayEn: 'Tuesday',
      timeRange: '08:00 - 10:30',
      roomId: 'Lab Rekayasa Web C1',
      roomEn: 'Web Engineering Lab C1',
      attended: 12,
      totalSessions: 14,
      sick: 1,
      permit: 0,
      alpha: 1,
      statusId: 'Selesai',
      statusEn: 'Completed',
      tasksDone: '0/2 tugas',
    ),
    TechfiyCourseMeta(
      code: 'PTI-102',
      nameId: 'Pemrograman Dasar & Algoritma',
      nameEn: 'Programming Fundamentals & Algorithms',
      lecturer: 'Drs. Hendra Kusuma, M.Kom.',
      sks: 3,
      dayId: 'Rabu',
      dayEn: 'Wednesday',
      timeRange: '08:00 - 10:30',
      roomId: 'Lab Algoritma A1',
      roomEn: 'Algorithm Lab A1',
      attended: 14,
      totalSessions: 14,
      sick: 0,
      permit: 0,
      alpha: 0,
      statusId: 'Selesai',
      statusEn: 'Completed',
      tasksDone: '0/2 tugas',
    ),
    TechfiyCourseMeta(
      code: 'PTI-210',
      nameId: 'Desain Industri & UI/UX',
      nameEn: 'Industrial Design & UI/UX',
      lecturer: 'Nadia Putri, S.Ds., M.Des.',
      sks: 2,
      dayId: 'Kamis',
      dayEn: 'Thursday',
      timeRange: '10:00 - 11:40',
      roomId: 'Studio Desain D202',
      roomEn: 'Design Studio D202',
      attended: 11,
      totalSessions: 12,
      sick: 0,
      permit: 1,
      alpha: 0,
      statusId: 'Selesai',
      statusEn: 'Completed',
      tasksDone: '0/2 tugas',
    ),
    TechfiyCourseMeta(
      code: 'PTI-305',
      nameId: 'Pemodelan Perangkat Lunak',
      nameEn: 'Software Modeling',
      lecturer: 'Fajar Nugroho, S.Kom., M.Cs.',
      sks: 3,
      dayId: 'Jumat',
      dayEn: 'Friday',
      timeRange: '13:00 - 15:30',
      roomId: 'Ruang Seminar E102',
      roomEn: 'Seminar Room E102',
      attended: 12,
      totalSessions: 13,
      sick: 0,
      permit: 1,
      alpha: 0,
      statusId: 'Berlangsung',
      statusEn: 'Ongoing',
      tasksDone: '0/2 tugas',
    ),
  ];
}
