import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/curriculum_data.dart';
import '../../state/history_navigation_service.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

extension _CurriculumAssignmentSafeExt on CurriculumAssignment {
  String get safeDueDateId {
    try {
      final val = (this as dynamic).deadlineId;
      if (val != null) return val.toString();
    } catch (_) {}
    try {
      final val = (this as dynamic).dueId;
      if (val != null) return val.toString();
    } catch (_) {}
    try {
      final val = (this as dynamic).deadline;
      if (val != null) return val.toString();
    } catch (_) {}
    return 'Tenggat Minggu Ini · 23.59 WIB';
  }

  String get safeDueDateEn {
    try {
      final val = (this as dynamic).deadlineEn;
      if (val != null) return val.toString();
    } catch (_) {}
    try {
      final val = (this as dynamic).dueEn;
      if (val != null) return val.toString();
    } catch (_) {}
    try {
      final val = (this as dynamic).deadline;
      if (val != null) return val.toString();
    } catch (_) {}
    return 'Due This Week · 11:59 PM';
  }
}

class MateriScreen extends StatefulWidget {
  final TechfiyController controller;
  final bool openAssignmentsDirectly;
  final String? initialCourseCode;
  final int? initialChapterNumber;

  const MateriScreen({
    super.key,
    required this.controller,
    this.openAssignmentsDirectly = false,
    this.initialCourseCode,
    this.initialChapterNumber,
  });

  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen> {
  CurriculumCourse? _selectedCourse;
  CurriculumChapter? _selectedChapter;
  CurriculumAssignment? _selectedAssignment;
  int _selectedTab = 0; // 0 = Modul Bab, 1 = Tugas

  final TextEditingController _answerController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final Map<String, String> _savedNotes = <String, String>{};
  final Map<String, String> _savedLinks = <String, String>{};
  final Map<String, String> _savedAttachments = <String, String>{};
  final Map<String, String> _savedTimestamps = <String, String>{};
  String? _selectedFileName;

  @override
  void initState() {
    super.initState();
    final courses = CurriculumRepository.courses;
    if (courses.isEmpty) return;

    if (widget.initialCourseCode != null) {
      final matchedCourse = courses.firstWhere(
        (c) => c.code.toLowerCase() == widget.initialCourseCode!.toLowerCase(),
        orElse: () => courses.first,
      );
      _selectedCourse = matchedCourse;

      if (widget.openAssignmentsDirectly) {
        _selectedTab = 1;
      } else if (widget.initialChapterNumber != null) {
        final matchedChapter = matchedCourse.chapters.firstWhere(
          (ch) => ch.number == widget.initialChapterNumber,
          orElse: () => matchedCourse.chapters.first,
        );
        _selectedChapter = matchedChapter;
      }
    } else if (widget.openAssignmentsDirectly) {
      _selectedCourse = courses.first;
      _selectedTab = 1;
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  void _openChapterReader(CurriculumCourse course, CurriculumChapter chapter) {
    HistoryNavigationService.registerTarget(
      titleId:
          'Menyelesaikan Bab ${chapter.number}: ${chapter.titleId} (${course.titleId})',
      titleEn:
          'Completed Chapter ${chapter.number}: ${chapter.titleEn} (${course.titleEn})',
      target: HistoryNavigationTarget(
        type: HistoryTargetType.materiChapter,
        courseCode: course.code,
        chapterNumber: chapter.number,
      ),
    );
    setState(() {
      _selectedChapter = chapter;
    });
  }

  void _openAssignmentDetail(CurriculumAssignment assignment) {
    _answerController.text = _savedNotes[assignment.id] ?? '';
    _linkController.text = _savedLinks[assignment.id] ?? '';
    _selectedFileName = _savedAttachments[assignment.id];
    setState(() {
      _selectedAssignment = assignment;
    });
  }

  void _submitAssignment(
    CurriculumCourse course,
    CurriculumAssignment assignment,
  ) {
    final isEn = widget.controller.isEnglish;
    final note = _answerController.text.trim();
    final link = _linkController.text.trim();

    if (note.isEmpty && link.isEmpty && _selectedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            isEn ? 'Please fill in notes, a link, or attach a file first.' : 'Isi catatan jawaban, tautan, atau lampirkan berkas terlebih dahulu.',
            style: GoogleFonts.dmSans(fontWeight: FontWeight.w500),
          ),
        ),
      );
      return;
    }

    final firstSubmission = !assignment.isSubmitted;
    final titleId =
        'Mengumpulkan tugas: ${assignment.titleId} (${course.titleId})';
    final titleEn =
        'Submitted assignment: ${assignment.titleEn} (${course.titleEn})';

    HistoryNavigationService.registerTarget(
      titleId: titleId,
      titleEn: titleEn,
      target: HistoryNavigationTarget(
        type: HistoryTargetType.tugasDetail,
        courseCode: course.code,
      ),
    );

    setState(() {
      assignment.isSubmitted = true;
      _savedNotes[assignment.id] = note;
      if (link.isNotEmpty) {
        _savedLinks[assignment.id] = link;
      } else {
        _savedLinks.remove(assignment.id);
      }
      if (_selectedFileName != null) {
        _savedAttachments[assignment.id] = _selectedFileName!;
      }
      _savedTimestamps[assignment.id] = isEn
          ? 'Submitted just now'
          : 'Dikumpulkan baru saja';
    });

    if (firstSubmission) {
      widget.controller.addXp(50, titleId: titleId, titleEn: titleEn);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        content: Text(
          firstSubmission
              ? (isEn
                    ? 'Assignment submitted! (+50 XP)'
                    : 'Tugas berhasil dikumpulkan! (+50 XP)')
              : (isEn
                    ? 'Assignment submission updated!'
                    : 'Pengumpulan tugas berhasil diperbarui!'),
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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

    Widget activeView;
    if (_selectedCourse == null) {
      activeView = _buildCourseListOverview(
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else if (_selectedChapter != null) {
      activeView = _buildChapterReaderPage(
        course: _selectedCourse!,
        chapter: _selectedChapter!,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else if (_selectedAssignment != null) {
      activeView = _buildAssignmentDetailView(
        course: _selectedCourse!,
        assignment: _selectedAssignment!,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else {
      activeView = _buildCourseDetailView(
        course: _selectedCourse!,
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
              maxWidth: _selectedCourse == null ? 980 : 880,
            ),
            child: activeView,
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 1. DAFTAR 6 MATA KULIAH
  // =========================================================================
  Widget _buildCourseListOverview({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final courses = CurriculumRepository.courses;

    Widget buildCourseCard(CurriculumCourse course, int index) {
      final totalBab = course.chapters.length;
      final doneBab = course.completedChaptersCount;
      final ratio = totalBab == 0 ? 0.0 : doneBab / totalBab;
      final taskCount = course.assignments.length;

      return Material(
        color: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: index == 0 && !isDark
                ? const Color(0xFF99F6E4)
                : borderColor,
          ),
        ),
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedCourse = course;
              _selectedChapter = null;
              _selectedAssignment = null;
              _selectedTab = 0;
            });
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: isDark
                        ? course.accentColor.withValues(alpha: 0.18)
                        : course.softBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      course.icon,
                      size: 22,
                      color: course.accentColor,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? course.titleEn : course.titleId,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isEn
                            ? '$doneBab/$totalBab chapters · $taskCount tasks'
                            : '$doneBab/$totalBab bab · $taskCount tugas',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: subColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 5,
                          backgroundColor: isDark
                              ? AppColors.darkSurfaceElevated
                              : const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rows = <Widget>[];
    if (isMobile) {
      for (int i = 0; i < courses.length; i++) {
        rows.add(buildCourseCard(courses[i], i));
        if (i != courses.length - 1) rows.add(const SizedBox(height: 12));
      }
    } else {
      for (int i = 0; i < courses.length; i += 2) {
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: buildCourseCard(courses[i], i)),
                const SizedBox(width: 16),
                Expanded(
                  child: i + 1 < courses.length
                      ? buildCourseCard(courses[i + 1], i + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
        if (i + 2 < courses.length) rows.add(const SizedBox(height: 14));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEn ? 'Learning Materials' : 'Materi Pembelajaran',
          style: GoogleFonts.plusJakartaSans(
            fontSize: isMobile ? 20 : 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          isEn ? 'Select a course to study chapter modules and assignments' : 'Pilih mata kuliah untuk mempelajari modul bab dan mengerjakan tugas',
          style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
        ),
        const SizedBox(height: 18),
        ...rows,
      ],
    );
  }

  // =========================================================================
  // 2. DETAIL MATA KULIAH (TAB MODUL BAB & TAB TUGAS)
  // =========================================================================
  Widget _buildCourseDetailView({
    required CurriculumCourse course,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final totalBab = course.chapters.length;
    final doneBab = course.completedChaptersCount;
    final taskCount = course.assignments.length;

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
                onTap: () => setState(() => _selectedCourse = null),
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
                    isEn ? course.titleEn : course.titleId,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 19 : 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn
                        ? '${course.lecturer} · $doneBab/$totalBab chapters completed'
                        : '${course.lecturer} · $doneBab/$totalBab bab selesai',
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Segmented Tabs: Modul Bab | Tugas
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SegmentTabButton(
                  label: isEn
                      ? 'Chapter Modules ($totalBab)'
                      : 'Modul Bab ($totalBab)',
                  isSelected: _selectedTab == 0,
                  isDark: isDark,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
              ),
              Expanded(
                child: _SegmentTabButton(
                  label: isEn
                      ? 'Assignments ($taskCount)'
                      : 'Tugas ($taskCount)',
                  isSelected: _selectedTab == 1,
                  isDark: isDark,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (_selectedTab == 0)
          ...course.chapters.map((chapter) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: borderColor),
                ),
                child: InkWell(
                  onTap: () => _openChapterReader(course, chapter),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: chapter.isRead
                                ? const Color(0xFFECFDF5)
                                : (isDark
                                      ? AppColors.darkSurfaceElevated
                                      : const Color(0xFFF1F5F9)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: chapter.isRead
                                ? const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 18,
                                    color: Color(0xFF059669),
                                  )
                                : Text(
                                    '${chapter.number}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: subColor,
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
                                isEn ? chapter.titleEn : chapter.titleId,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isEn ? chapter.summaryEn : chapter.summaryId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: subColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isEn
                              ? '${chapter.readMinutes} min'
                              : '${chapter.readMinutes} mnt',
                          style: GoogleFonts.dmSans(
                            fontSize: 11.5,
                            color: subColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19,
                          color: subColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          })
        else
          ...course.assignments.map((assignment) {
            final submitted = assignment.isSubmitted;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: borderColor),
                ),
                child: InkWell(
                  onTap: () => _openAssignmentDetail(assignment),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: submitted
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            submitted
                                ? Icons.task_alt_rounded
                                : Icons.assignment_outlined,
                            size: 20,
                            color: submitted
                                ? const Color(0xFF059669)
                                : const Color(0xFFD97706),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn ? assignment.titleEn : assignment.titleId,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isEn
                                    ? assignment.safeDueDateEn
                                    : assignment.safeDueDateId,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: subColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: submitted
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: submitted
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFFFDE68A),
                            ),
                          ),
                          child: Text(
                            submitted
                                ? (isEn ? 'Submitted' : 'Sudah Dikumpulkan')
                                : (isEn
                                      ? 'Not Submitted'
                                      : 'Belum Dikumpulkan'),
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: submitted
                                  ? const Color(0xFF047857)
                                  : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19,
                          color: subColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  // =========================================================================
  // 3. HALAMAN BACAAN MATERI PENUH (RINGKASAN & TEKS BACAAN)
  // =========================================================================
  Widget _buildChapterReaderPage({
    required CurriculumCourse course,
    required CurriculumChapter chapter,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final courseName = isEn ? course.titleEn : course.titleId;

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
                onTap: () => setState(() => _selectedChapter = null),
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
                    isEn
                        ? '$courseName · Chapter Module ${chapter.number} · ${chapter.readMinutes} min read'
                        : '$courseName · Modul Bab ${chapter.number} · ${chapter.readMinutes} mnt baca',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn ? chapter.titleEn : chapter.titleId,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 19 : 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Kartu Ringkasan Materi
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.primary.withValues(alpha: 0.14)
                : const Color(0xFFF0FDFA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : const Color(0xFFCCFBF1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn ? 'Material Summary' : 'Ringkasan Materi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isEn ? chapter.summaryEn : chapter.summaryId,
                style: GoogleFonts.dmSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                  color: isDark
                      ? const Color(0xFF99F6E4)
                      : const Color(0xFF0F766E),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Kartu Teks Bacaan Modul
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 18 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn ? 'Reading Content' : 'Teks Bacaan Modul',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isEn ? chapter.contentEn : chapter.contentId,
                style: GoogleFonts.dmSans(
                  fontSize: 14.5,
                  height: 1.75,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : const Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: chapter.isRead
                      ? null
                      : () {
                          final titleId =
                              'Menyelesaikan Bab ${chapter.number}: ${chapter.titleId} (${course.titleId})';
                          final titleEn =
                              'Completed Chapter ${chapter.number}: ${chapter.titleEn} (${course.titleEn})';

                          HistoryNavigationService.registerTarget(
                            titleId: titleId,
                            titleEn: titleEn,
                            target: HistoryNavigationTarget(
                              type: HistoryTargetType.materiChapter,
                              courseCode: course.code,
                              chapterNumber: chapter.number,
                            ),
                          );

                          setState(() {
                            chapter.isRead = true;
                          });

                          widget.controller.addXp(
                            25,
                            titleId: titleId,
                            titleEn: titleEn,
                          );
                        },
                  icon: Icon(
                    chapter.isRead
                        ? Icons.check_circle_rounded
                        : Icons.task_alt_rounded,
                    size: 18,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: const Color(0xFFECFDF5),
                    disabledForegroundColor: const Color(0xFF047857),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  label: Text(
                    chapter.isRead
                        ? (isEn ? 'Completed Reading' : 'Materi Sudah Dibaca')
                        : (isEn
                              ? 'Mark as Completed (+25 XP)'
                              : 'Tandai Selesai Membaca (+25 XP)'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // 4. HALAMAN PENGUMPULAN TUGAS
  // =========================================================================
  Widget _buildAssignmentDetailView({
    required CurriculumCourse course,
    required CurriculumAssignment assignment,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final submitted = assignment.isSubmitted;
    final statusTimestamp = _savedTimestamps[assignment.id];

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
                onTap: () => setState(() => _selectedAssignment = null),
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
                    isEn ? course.titleEn : course.titleId,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn ? assignment.titleEn : assignment.titleId,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 18.5 : 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Kartu Instruksi Tugas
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: submitted
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: submitted
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFFFDE68A),
                      ),
                    ),
                    child: Text(
                      submitted
                          ? (isEn ? 'Submitted' : 'Sudah Dikumpulkan')
                          : (isEn ? 'Not Submitted' : 'Belum Dikumpulkan'),
                      style: GoogleFonts.dmSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: submitted
                            ? const Color(0xFF047857)
                            : const Color(0xFFB45309),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    isEn ? assignment.safeDueDateEn : assignment.safeDueDateId,
                    style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
                  ),
                ],
              ),
              if (statusTimestamp != null) ...[
                const SizedBox(height: 8),
                Text(
                  statusTimestamp,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                isEn ? 'Task Instructions' : 'Instruksi Tugas',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isEn ? assignment.descriptionEn : assignment.descriptionId,
                style: GoogleFonts.dmSans(
                  fontSize: 13.5,
                  height: 1.55,
                  color: subColor,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Form Pengumpulan Tugas
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 22),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn ? 'Submission Form' : 'Form Pengumpulan Tugas',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isEn ? 'Answer Notes' : 'Catatan Jawaban',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _answerController,
                minLines: 4,
                maxLines: 6,
                style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                decoration: InputDecoration(
                  hintText: isEn
                      ? 'Write a brief summary of your solution...'
                      : 'Tulis ringkasan hasil pengerjaan tugas Anda...',
                  hintStyle: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isEn
                    ? 'Repository / Google Drive Link (Optional)'
                    : 'Tautan GitHub / Google Drive (Opsional)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _linkController,
                style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                decoration: InputDecoration(
                  hintText: 'https://github.com/username/tugas-kuliah',
                  hintStyle: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  prefixIcon: const Icon(Icons.link_rounded, size: 19),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isEn ? 'Attachment File' : 'Lampiran Berkas',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: () {
                  setState(() {
                    _selectedFileName =
                        'Laporan_Tugas_${course.code}_Alimiana.pdf';
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.upload_file_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedFileName ??
                              (isEn
                                  ? 'Click to attach PDF / ZIP file'
                                  : 'Klik untuk melampirkan berkas PDF / ZIP'),
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: _selectedFileName != null
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: _selectedFileName != null
                                ? AppColors.primary
                                : subColor,
                          ),
                        ),
                      ),
                      if (_selectedFileName != null)
                        IconButton(
                          onPressed: () =>
                              setState(() => _selectedFileName = null),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _submitAssignment(course, assignment),
                  icon: const Icon(Icons.send_rounded, size: 17),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  label: Text(
                    submitted
                        ? (isEn ? 'Update Submission' : 'Perbarui Pengumpulan')
                        : (isEn
                              ? 'Submit Assignment (+50 XP)'
                              : 'Kirim Tugas (+50 XP)'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _SegmentTabButton({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? (isDark
                ? AppColors.primary.withValues(alpha: 0.2)
                : const Color(0xFFF0FDFA))
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.primary
                    : (isDark
                          ? AppColors.darkTextSecondary
                          : const Color(0xFF64748B)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
