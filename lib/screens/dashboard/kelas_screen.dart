import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../models/techfiy_course_meta.dart';
import '../../state/history_navigation_service.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/techfiy_skeleton.dart';

typedef CourseJsonMap = Map<String, dynamic>;
typedef CourseQuerySnapshot = QuerySnapshot<CourseJsonMap>;
typedef CourseMetaList = List<TechfiyCourseMeta>;

enum _KelasSubView { list, qrScanner, attendanceHistory }

class KelasScreen extends StatefulWidget {
  final TechfiyController controller;
  final VoidCallback? onOpenMateriTab;
  final VoidCallback? onBackToDashboard;
  final String? initialCourseCode;
  final bool openHistoryDirectly;

  const KelasScreen({
    super.key,
    required this.controller,
    this.onOpenMateriTab,
    this.onBackToDashboard,
    this.initialCourseCode,
    this.openHistoryDirectly = false,
  });

  @override
  State<KelasScreen> createState() => _KelasScreenState();
}

class _KelasScreenState extends State<KelasScreen> {
  String _selectedDay = 'Semua';
  _KelasSubView _subView = _KelasSubView.list;
  TechfiyCourseMeta? _activeCourse;

  late final Stream<CourseQuerySnapshot> _coursesStream;

  final Set<String> _recordedTodayCodes = <String>{'PTI-201'};

  static const CourseMetaList _courses = TechfiyCourseMeta.defaultCourses;

  static const List<String> _dayOrder = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  @override
  void initState() {
    super.initState();
    _coursesStream = FirebaseFirestore.instance
        .collection('courses')
        .snapshots();

    if (widget.openHistoryDirectly) {
      final matched = _courses.firstWhere(
        (c) =>
            widget.initialCourseCode != null &&
            c.code.toLowerCase() == widget.initialCourseCode!.toLowerCase(),
        orElse: () => _courses.first,
      );
      _activeCourse = matched;
      _subView = _KelasSubView.attendanceHistory;
    }
  }

  void _openQrScanner(TechfiyCourseMeta course) {
    setState(() {
      _activeCourse = course;
      _subView = _KelasSubView.qrScanner;
    });
  }

  void _openAttendanceHistory(TechfiyCourseMeta course) {
    setState(() {
      _activeCourse = course;
      _subView = _KelasSubView.attendanceHistory;
    });
  }

  void _recordQrAttendance(TechfiyCourseMeta course, {String? scannedCode}) {
    final isEn = widget.controller.isEnglish;
    if (_recordedTodayCodes.contains(course.code)) return;

    final titleId = 'Presensi QR Kelas: ${course.nameId}';
    final titleEn = 'QR Class Attendance: ${course.nameEn}';

    HistoryNavigationService.registerTarget(
      titleId: titleId,
      titleEn: titleEn,
      target: HistoryNavigationTarget(
        type: HistoryTargetType.presensiHistory,
        courseCode: course.code,
      ),
    );

    setState(() {
      _recordedTodayCodes.add(course.code);
    });

    widget.controller.addXp(15, titleId: titleId, titleEn: titleEn);

    final suffix = scannedCode != null && scannedCode.isNotEmpty
        ? ' ($scannedCode)'
        : '';

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        content: Text(
          isEn
              ? 'QR detected$suffix! Today\'s attendance recorded (+15 XP)'
              : 'QR terdeteksi$suffix! Presensi hari ini tercatat (+15 XP)',
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  int _effectiveAttendedFor(TechfiyCourseMeta course) {
    final isRecordedToday = _recordedTodayCodes.contains(course.code);
    return isRecordedToday && course.code != 'PTI-201'
        ? (course.attended + 1).clamp(0, course.totalSessions)
        : course.attended;
  }

  TechfiyCourseMeta _resolveLiveCourse(
    TechfiyCourseMeta target,
    CourseMetaList liveCourses,
  ) {
    return liveCourses.firstWhere(
      (c) => c.code.toLowerCase() == target.code.toLowerCase(),
      orElse: () => target,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 680;

    return StreamBuilder<CourseQuerySnapshot>(
      stream: _coursesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Text(
                  'Gagal memuat jadwal dari Firestore:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Container(
            color: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 28,
                isMobile ? 16 : 24,
                isMobile ? 16 : 28,
                36,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 940),
                  child: TechfiyCourseListSkeleton(),
                ),
              ),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        final liveCourses = docs.isNotEmpty
            ? (docs
                  .map((d) => TechfiyCourseMeta.fromFirestore(d.data()))
                  .toList()
                ..sort((a, b) => a.code.compareTo(b.code)))
            : _courses;

        return _buildScreenBody(context, liveCourses);
      },
    );
  }

  Widget _buildScreenBody(BuildContext context, CourseMetaList courses) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 680;

    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    final resolvedActiveCourse = _activeCourse != null
        ? _resolveLiveCourse(_activeCourse!, courses)
        : null;

    Widget content;
    if (_subView == _KelasSubView.qrScanner && resolvedActiveCourse != null) {
      content = _buildQrScannerView(
        course: resolvedActiveCourse,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else if (_subView == _KelasSubView.attendanceHistory &&
        resolvedActiveCourse != null) {
      content = _buildAttendanceHistoryView(
        course: resolvedActiveCourse,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else {
      content = _buildKelasOverview(
        courses: courses,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    }

    return Container(
      color: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 28,
          isMobile ? 16 : 24,
          isMobile ? 16 : 28,
          36,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _subView == _KelasSubView.list ? 940 : 780,
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _buildKelasOverview({
    required CourseMetaList courses,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final hasSaturday = courses.any((c) => c.dayId == 'Sabtu');
    final days = [
      'Semua',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      if (hasSaturday) 'Sabtu',
    ];

    final activeDayFilter = days.contains(_selectedDay)
        ? _selectedDay
        : 'Semua';
    final filtered = activeDayFilter == 'Semua'
        ? courses
        : courses.where((item) => item.dayId == activeDayFilter).toList();

    final groupedByDay = <String, CourseMetaList>{};
    for (final day in _dayOrder) {
      final matching = filtered.where((c) => c.dayId == day).toList();
      if (matching.isNotEmpty) {
        groupedByDay[day] = matching;
      }
    }
    for (final item in filtered) {
      if (!_dayOrder.contains(item.dayId)) {
        groupedByDay.putIfAbsent(item.dayId, () => []).add(item);
      }
    }

    final featuredCourse = courses.firstWhere(
      (c) => c.code.toUpperCase() == 'PTI-201',
      orElse: () => courses.isNotEmpty ? courses.first : _courses.first,
    );

    int totalAttendedAll = 0;
    int totalSessionsAll = 0;
    for (final c in courses) {
      totalAttendedAll += _effectiveAttendedFor(c);
      totalSessionsAll += c.totalSessions;
    }
    final overallRatio = totalSessionsAll == 0
        ? 0.0
        : totalAttendedAll / totalSessionsAll;
    final overallPct = (overallRatio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (widget.onBackToDashboard != null) ...[
              Material(
                color: surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: borderColor),
                ),
                child: InkWell(
                  onTap: widget.onBackToDashboard,
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 18,
                        color: titleColor,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Classes & Attendance' : 'Kelas & Presensi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 20 : 23,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn
                        ? 'Class schedule, live QR camera scanner, and attendance summary'
                        : 'Jadwal kuliah, pemindai kamera QR presensi, dan rekap kehadiran',
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.tealBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.fact_check_outlined,
                      size: 19,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn
                              ? 'Semester Attendance Progress'
                              : 'Progres Kehadiran Semester',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          isEn
                              ? '$totalAttendedAll of $totalSessionsAll sessions attended'
                              : '$totalAttendedAll dari $totalSessionsAll pertemuan tercatat hadir',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$overallPct%',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: overallRatio,
                  minHeight: 8,
                  backgroundColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEn
                        ? 'Minimum exam requirement: 75%'
                        : 'Syarat minimal mengikuti ujian: 75%',
                    style: GoogleFonts.dmSans(fontSize: 11.5, color: subColor),
                  ),
                  InkWell(
                    onTap: () => _openAttendanceHistory(featuredCourse),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Text(
                        isEn ? 'View History' : 'Lihat Riwayat',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.darkPrimary
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: days.map((day) {
              final isSelected = activeDayFilter == day;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: surfaceColor,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : borderColor,
                  ),
                  labelStyle: GoogleFonts.dmSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : subColor,
                  ),
                  label: Text(day),
                  onSelected: (_) => setState(() => _selectedDay = day),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.primary.withValues(alpha: 0.14)
                : const Color(0xFFF0FDFA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : const Color(0xFF99F6E4),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.schedule_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Class In Session' : 'Kelas Sedang Berlangsung',
                      style: GoogleFonts.dmSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkPrimary
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn ? featuredCourse.nameEn : featuredCourse.nameId,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${featuredCourse.timeRange} • ${isEn ? featuredCourse.roomEn : featuredCourse.roomId}',
                      style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
                    ),
                  ],
                ),
              ),
              if (!isMobile)
                ElevatedButton.icon(
                  onPressed: () => _openQrScanner(featuredCourse),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  label: Text(
                    isEn ? 'Scan QR' : 'Scan QR',
                    style: GoogleFonts.dmSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        ...groupedByDay.entries.map((entry) {
          final dayCourses = entry.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.key,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    isEn
                        ? '${dayCourses.length} classes'
                        : '${dayCourses.length} kelas',
                    style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...dayCourses.map((course) {
                final isRecordedToday = _recordedTodayCodes.contains(
                  course.code,
                );
                final effectiveAttended = _effectiveAttendedFor(course);
                final pct = ((effectiveAttended / course.totalSessions) * 100)
                    .round();

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: EdgeInsets.all(isMobile ? 16 : 20),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${course.code} · ${course.sks} SKS',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isRecordedToday
                                  ? (isDark
                                        ? const Color(0xFF064E3B)
                                        : const Color(0xFFECFDF5))
                                  : (isDark
                                        ? AppColors.darkSurfaceElevated
                                        : const Color(0xFFF1F5F9)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isRecordedToday
                                  ? (isEn
                                        ? 'QR Recorded Today'
                                        : 'Presensi Tercatat')
                                  : (isEn ? course.statusEn : course.statusId),
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isRecordedToday
                                    ? const Color(0xFF10B981)
                                    : subColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isEn ? course.nameEn : course.nameId,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${course.lecturer} • ${course.dayId}, ${course.timeRange} · ${isEn ? course.roomEn : course.roomId}',
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          color: subColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEn ? 'Attendance' : 'Kehadiran',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                          Text(
                            isEn
                                ? 'Present $pct% ($effectiveAttended/${course.totalSessions})'
                                : 'Hadir $pct% ($effectiveAttended/${course.totalSessions})',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: effectiveAttended / course.totalSessions,
                          minHeight: 6,
                          backgroundColor: isDark
                              ? AppColors.darkSurfaceElevated
                              : const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _openQrScanner(course),
                              icon: const Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 16,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              label: Text(
                                isEn ? 'Scan QR' : 'Scan QR Presensi',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openAttendanceHistory(course),
                              icon: const Icon(Icons.history_rounded, size: 16),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: titleColor,
                                side: BorderSide(color: borderColor),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              label: Text(
                                isEn ? 'History' : 'Riwayat Kehadiran',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildQrScannerView({
    required TechfiyCourseMeta course,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final isRecorded = _recordedTodayCodes.contains(course.code);
    final effectiveAttended = _effectiveAttendedFor(course);
    final ratio = effectiveAttended / course.totalSessions;
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: borderColor),
              ),
              child: InkWell(
                onTap: () => setState(() => _subView = _KelasSubView.list),
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: titleColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'QR Attendance Scanner' : 'Pemindai QR Presensi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 19 : 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn ? course.nameEn : course.nameId,
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${course.code} · ${course.sks} SKS',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEn ? course.nameEn : course.nameId,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          course.lecturer,
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            color: subColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${course.dayId}, ${course.timeRange} · ${isEn ? course.roomEn : course.roomId}',
                          style: GoogleFonts.dmSans(
                            fontSize: 11.5,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        isEn ? 'Attendance' : 'Kehadiran',
                        style: GoogleFonts.dmSans(
                          fontSize: 11.5,
                          color: subColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$pct% ($effectiveAttended/${course.totalSessions})',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.darkPrimary
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 7,
                  backgroundColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              _QrCameraScannerBox(
                isEn: isEn,
                isRecorded: isRecorded,
                height: isMobile ? 260 : 300,
                onQrDetected: (rawCode) =>
                    _recordQrAttendance(course, scannedCode: rawCode),
              ),

              const SizedBox(height: 14),

              Center(
                child: Text(
                  isEn
                      ? 'Point the camera at the QR code displayed by the lecturer in class to record today\'s attendance automatically'
                      : 'Arahkan kamera ke kode QR yang ditampilkan dosen di kelas untuk memindai dan mencatat kehadiran otomatis',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
                ),
              ),

              const SizedBox(height: 16),

              if (isMobile) ...[
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _recordQrAttendance(course),
                    icon: Icon(
                      isRecorded
                          ? Icons.check_circle_outline_rounded
                          : Icons.qr_code_scanner_rounded,
                      size: 17,
                      color: const Color(0xFF059669),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                          : const Color(0xFFECFDF5),
                      side: const BorderSide(color: Color(0xFF10B981)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    label: Text(
                      isRecorded
                          ? (isEn
                                ? 'Today\'s Attendance Recorded'
                                : 'Presensi Hari Ini Tercatat')
                          : (isEn
                                ? 'Manual Check-in Fallback'
                                : 'Catat Presensi Manual'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: widget.onOpenMateriTab,
                    icon: Icon(
                      Icons.menu_book_outlined,
                      size: 17,
                      color: titleColor,
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: surfaceColor,
                      side: BorderSide(color: borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    label: Text(
                      isEn ? 'Open Chapter Materials' : 'Buka Materi Bab',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                  ),
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: () => _recordQrAttendance(course),
                          icon: Icon(
                            isRecorded
                                ? Icons.check_circle_outline_rounded
                                : Icons.qr_code_scanner_rounded,
                            size: 17,
                            color: const Color(0xFF10B981),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF064E3B)
                                      .withValues(alpha: 0.45)
                                : const Color(0xFFECFDF5),
                            side: const BorderSide(color: Color(0xFF10B981)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          label: Text(
                            isRecorded
                                ? (isEn
                                      ? 'Today\'s Attendance Recorded'
                                      : 'Presensi Hari Ini Tercatat')
                                : (isEn
                                      ? 'Manual Check-in Fallback'
                                      : 'Catat Presensi Manual'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: widget.onOpenMateriTab,
                          icon: Icon(
                            Icons.menu_book_outlined,
                            size: 17,
                            color: titleColor,
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: surfaceColor,
                            side: BorderSide(color: borderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          label: Text(
                            isEn ? 'Open Chapter Materials' : 'Buka Materi Bab',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceHistoryView({
    required TechfiyCourseMeta course,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final attended = _effectiveAttendedFor(course);
    final total = course.totalSessions;
    final izinCount = (total - attended) > 0 ? 1 : 0;
    final alphaCount = (total - attended - izinCount).clamp(0, total);
    final pct = ((attended / total) * 100).round();

    const dates = [
      '27 Nov 2026',
      '16 Nov 2026',
      '9 Nov 2026',
      '2 Nov 2026',
      '26 Okt 2026',
      '19 Okt 2026',
      '12 Okt 2026',
      '5 Okt 2026',
      '28 Sep 2026',
      '21 Sep 2026',
      '14 Sep 2026',
      '7 Sep 2026',
      '31 Agu 2026',
      '24 Agu 2026',
      '17 Agu 2026',
    ];

    const topics = [
      'Modul Bab 5: Transaksi, ACID, dan Indeks',
      'Modul Bab 4: Kueri SQL Lanjutan & Join',
      'Modul Bab 3: Normalisasi Data (1NF–BCNF)',
      'Modul Bab 2: Entity Relationship Diagram (ERD)',
      'Modul Bab 1: Pengantar Sistem Basis Data',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: borderColor),
              ),
              child: InkWell(
                onTap: () => setState(() => _subView = _KelasSubView.list),
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: titleColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Attendance History' : 'Riwayat Kehadiran',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 19 : 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn ? course.nameEn : course.nameId,
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEn ? 'Attendance Progress' : 'Progres Kehadiran',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    isEn
                        ? 'Present $pct% ($attended/$total)'
                        : 'Hadir $pct% ($attended/$total)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: attended / total,
                  minHeight: 8,
                  backgroundColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _AttendanceStatBox(
                      label: isEn ? 'Present' : 'Hadir',
                      count: '$attended',
                      valueColor: const Color(0xFF10B981),
                      borderColor: borderColor,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AttendanceStatBox(
                      label: isEn ? 'Sick' : 'Sakit',
                      count: '0',
                      valueColor: const Color(0xFFF59E0B),
                      borderColor: borderColor,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AttendanceStatBox(
                      label: isEn ? 'Excused' : 'Izin',
                      count: '$izinCount',
                      valueColor: const Color(0xFF0EA5E9),
                      borderColor: borderColor,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AttendanceStatBox(
                      label: 'Alpha',
                      count: '$alphaCount',
                      valueColor: const Color(0xFFF43F5E),
                      borderColor: borderColor,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        ...List.generate(total, (index) {
          final meetingNumber = total - index;
          final isManual = meetingNumber == 13 || meetingNumber == 10;
          final isIzin = izinCount > 0 && meetingNumber == 6;
          final dateStr = dates[index % dates.length];
          final topicStr = topics[index % topics.length];

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 18,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            color: subColor,
                          ),
                          children: [
                            TextSpan(
                              text: isEn
                                  ? 'Meeting $meetingNumber'
                                  : 'Pertemuan $meetingNumber',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            TextSpan(
                              text:
                                  '  ·  $dateStr · ${course.timeRange}  (${isManual ? 'Manual' : 'QR'})',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topicStr,
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          color: subColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isIzin
                        ? (isDark
                              ? const Color(0xFF1E3A8A).withValues(alpha: 0.45)
                              : const Color(0xFFEFF6FF))
                        : (isDark
                              ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                              : const Color(0xFFECFDF5)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isIzin
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFF10B981),
                    ),
                  ),
                  child: Text(
                    isIzin
                        ? (isEn ? 'Excused' : 'Izin')
                        : (isEn ? 'Present' : 'Hadir'),
                    style: GoogleFonts.dmSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isIzin
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFF10B981),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _QrCameraScannerBox extends StatefulWidget {
  final bool isEn;
  final bool isRecorded;
  final double height;
  final void Function(String? rawCode) onQrDetected;

  const _QrCameraScannerBox({
    required this.isEn,
    required this.isRecorded,
    required this.height,
    required this.onQrDetected,
  });

  @override
  State<_QrCameraScannerBox> createState() => _QrCameraScannerBoxState();
}

class _QrCameraScannerBoxState extends State<_QrCameraScannerBox> {
  late final MobileScannerController _scannerController;
  bool _hasHandledDetection = false;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _handleBarcodeCapture(BarcodeCapture capture) {
    if (_hasHandledDetection || widget.isRecorded) return;
    if (capture.barcodes.isEmpty) return;

    final rawValue = capture.barcodes.first.rawValue;
    _hasHandledDetection = true;
    widget.onQrDetected(rawValue);
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: widget.height,
        color: const Color(0xFF061B1A),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _scannerController,
              onDetect: _handleBarcodeCapture,
              errorBuilder: (context, error) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.videocam_off_outlined,
                          size: 36,
                          color: Color(0xFF5EEAD4),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.isEn
                              ? 'Camera permission required or camera unavailable on this device.'
                              : 'Izin kamera diperlukan atau kamera tidak terdeteksi di perangkat ini.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            Positioned(
              left: 14,
              right: 14,
              top: 12,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.videocam_rounded,
                          size: 14,
                          color: widget.isRecorded
                              ? const Color(0xFF34D399)
                              : const Color(0xFF5EEAD4),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.isRecorded
                              ? (widget.isEn
                                    ? 'Attendance Recorded'
                                    : 'Presensi Tercatat')
                              : (widget.isEn
                                    ? 'Camera Active · Scanning QR'
                                    : 'Kamera Aktif · Memindai QR'),
                          style: GoogleFonts.dmSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Material(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => _scannerController.switchCamera(),
                      customBorder: const CircleBorder(),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.cameraswitch_outlined,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Center(
              child: Container(
                width: 165,
                height: 165,
                decoration: BoxDecoration(
                  color: widget.isRecorded
                      ? const Color(0xFF064E3B).withValues(alpha: 0.78)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.isRecorded
                        ? const Color(0xFF10B981)
                        : const Color(0xFF5EEAD4),
                    width: 2.2,
                  ),
                ),
                child: widget.isRecorded
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 38,
                            color: Color(0xFF10B981),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.isEn ? 'Verified!' : 'Presensi Berhasil!',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceStatBox extends StatelessWidget {
  final String label;
  final String count;
  final Color valueColor;
  final Color borderColor;
  final bool isDark;

  const _AttendanceStatBox({
    required this.label,
    required this.count,
    required this.valueColor,
    required this.borderColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11.5,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            count,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
