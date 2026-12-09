import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/curriculum_data.dart';
import '../../state/history_navigation_service.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/techfiy_skeleton.dart';

Map<String, dynamic> _docMap(DocumentSnapshot doc) {
  final raw = doc.data();
  if (raw is Map) {
    return raw.map((k, v) => MapEntry(k.toString(), v));
  }
  return {};
}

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
    return 'Tenggat Minggu Ini � 23.59 WIB';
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
    return 'Due This Week � 11:59 PM';
  }
}

class _MergedCourseItem {
  final String? firestoreDocId;
  final String code;
  final String titleId;
  final String titleEn;
  final String lecturer;
  final int sks;
  final int semester;
  final String description;
  final IconData icon;
  final Color accentColor;
  final Color softBgColor;
  final CurriculumCourse? localCourse;

  const _MergedCourseItem({
    this.firestoreDocId,
    required this.code,
    required this.titleId,
    required this.titleEn,
    required this.lecturer,
    this.sks = 3,
    this.semester = 3,
    this.description = '',
    required this.icon,
    required this.accentColor,
    required this.softBgColor,
    this.localCourse,
  });

  bool get isBuiltIn => localCourse != null;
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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  _MergedCourseItem? _selectedItem;
  CurriculumChapter? _selectedChapter;
  CurriculumAssignment? _selectedAssignment;
  int _selectedTab = 0; // 0 = Modul Bab, 1 = Tugas
  bool _initialSelectionHandled = false;

  final TextEditingController _answerController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final Map<String, String> _savedNotes = {};
  final Map<String, String> _savedLinks = {};
  final Map<String, String> _savedAttachments = {};
  final Map<String, String> _savedTimestamps = {};
  String? _selectedFileName;
  bool _isPickingFile = false;

  @override
  void dispose() {
    _answerController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  List<_MergedCourseItem> _mergeCourses(List<QueryDocumentSnapshot> cloudDocs) {
    final localCourses = CurriculumRepository.courses;
    final usedCloudIds = <String>{};
    final result = <_MergedCourseItem>[];

    // 1. Gabungkan mata kuliah bawaan dengan pembaruan dari Firestore (Dosen/SKS/Judul)
    for (final local in localCourses) {
      QueryDocumentSnapshot? matchedDoc;
      for (final doc in cloudDocs) {
        final d = _docMap(doc);
        final cloudCode = (d['code'] ?? '').toString().trim().toLowerCase();
        final cloudTitle = (d['title'] ?? '').toString().trim().toLowerCase();
        if ((cloudCode.isNotEmpty && cloudCode == local.code.toLowerCase()) ||
            (cloudTitle.isNotEmpty &&
                (cloudTitle == local.titleId.toLowerCase() ||
                    cloudTitle == local.titleEn.toLowerCase()))) {
          matchedDoc = doc;
          usedCloudIds.add(doc.id);
          break;
        }
      }

      if (matchedDoc != null) {
        final d = _docMap(matchedDoc);
        final cloudTitle = (d['title'] ?? '').toString().trim();
        final cloudLecturer = (d['lecturerName'] ?? '').toString().trim();
        result.add(
          _MergedCourseItem(
            firestoreDocId: matchedDoc.id,
            code: (d['code'] ?? local.code).toString(),
            titleId: cloudTitle.isNotEmpty ? cloudTitle : local.titleId,
            titleEn: cloudTitle.isNotEmpty ? cloudTitle : local.titleEn,
            lecturer: cloudLecturer.isNotEmpty
                ? cloudLecturer
                : local.lecturer,
            sks: (d['sks'] as num?)?.toInt() ?? 3,
            semester: (d['semester'] as num?)?.toInt() ?? 3,
            description: (d['description'] ?? '').toString(),
            icon: local.icon,
            accentColor: local.accentColor,
            softBgColor: local.softBgColor,
            localCourse: local,
          ),
        );
      } else {
        result.add(
          _MergedCourseItem(
            code: local.code,
            titleId: local.titleId,
            titleEn: local.titleEn,
            lecturer: local.lecturer,
            icon: local.icon,
            accentColor: local.accentColor,
            softBgColor: local.softBgColor,
            localCourse: local,
          ),
        );
      }
    }

    // 2. Tambahkan mata kuliah baru yang dibuat Admin di Firestore
    const palette = [
      (Color(0xFF0D9488), Color(0xFFCCFBF1)),
      (Color(0xFF0284C7), Color(0xFFE0F2FE)),
      (Color(0xFF7C3AED), Color(0xFFF3E8FF)),
      (Color(0xFFD97706), Color(0xFFFEF3C7)),
    ];

    int colorIdx = 0;
    for (final doc in cloudDocs) {
      if (usedCloudIds.contains(doc.id)) continue;
      final d = _docMap(doc);
      final title = (d['title'] ?? 'Mata Kuliah').toString();
      final code = (d['code'] ?? 'MK').toString();
      final lecturer = (d['lecturerName'] ?? 'Dosen Pengampu').toString();
      final pair = palette[colorIdx % palette.length];
      colorIdx++;

      result.add(
        _MergedCourseItem(
          firestoreDocId: doc.id,
          code: code,
          titleId: title,
          titleEn: title,
          lecturer: lecturer,
          sks: (d['sks'] as num?)?.toInt() ?? 3,
          semester: (d['semester'] as num?)?.toInt() ?? 3,
          description: (d['description'] ?? '').toString(),
          icon: Icons.menu_book_rounded,
          accentColor: pair.$1,
          softBgColor: pair.$2,
        ),
      );
    }

    return result;
  }

  void _applyInitialSelectionIfNeeded(List<_MergedCourseItem> mergedCourses) {
    if (_initialSelectionHandled || mergedCourses.isEmpty) return;
    _initialSelectionHandled = true;

    if (widget.initialCourseCode != null) {
      final matched = mergedCourses.firstWhere(
        (c) => c.code.toLowerCase() == widget.initialCourseCode!.toLowerCase(),
        orElse: () => mergedCourses.first,
      );
      _selectedItem = matched;

      if (widget.openAssignmentsDirectly) {
        _selectedTab = 1;
      } else if (widget.initialChapterNumber != null &&
          matched.localCourse != null &&
          matched.localCourse!.chapters.isNotEmpty) {
        final matchedChapter = matched.localCourse!.chapters.firstWhere(
          (ch) => ch.number == widget.initialChapterNumber,
          orElse: () => matched.localCourse!.chapters.first,
        );
        _selectedChapter = matchedChapter;
      }
    } else if (widget.openAssignmentsDirectly) {
      _selectedItem = mergedCourses.first;
      _selectedTab = 1;
    }
  }

  // XP otomatis bertambah saat materi diklik/dibuka
  void _openChapterReader(
    _MergedCourseItem item,
    CurriculumCourse course,
    CurriculumChapter chapter,
  ) {
    final isEn = widget.controller.isEnglish;
    final firstTimeRead = !chapter.isRead;
    final titleId =
        'Menyelesaikan Bab ${chapter.number}: ${chapter.titleId} (${item.titleId})';
    final titleEn =
        'Completed Chapter ${chapter.number}: ${chapter.titleEn} (${item.titleEn})';

    HistoryNavigationService.registerTarget(
      titleId: titleId,
      titleEn: titleEn,
      target: HistoryNavigationTarget(
        type: HistoryTargetType.materiChapter,
        courseCode: item.code,
        chapterNumber: chapter.number,
      ),
    );

    setState(() {
      chapter.isRead = true;
      _selectedChapter = chapter;
    });

    if (firstTimeRead) {
      widget.controller.addXp(25, titleId: titleId, titleEn: titleEn);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            isEn
                ? 'Material opened! +25 XP earned automatically'
                : 'Materi dibuka! +25 XP otomatis ditambahkan',
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
  }

  void _openAssignmentDetail(CurriculumAssignment assignment) {
    _answerController.text = _savedNotes[assignment.id] ?? '';
    _linkController.text = _savedLinks[assignment.id] ?? '';
    _selectedFileName = _savedAttachments[assignment.id];
    setState(() {
      _selectedAssignment = assignment;
    });
  }

  Future<void> _pickAttachmentFromDevice() async {
    if (_isPickingFile) return;
    final isEn = widget.controller.isEnglish;

    setState(() => _isPickingFile = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const [
          'pdf',
          'doc',
          'docx',
          'zip',
          'rar',
          'png',
          'jpg',
          'jpeg',
        ],
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;

      if (!mounted) return;
      setState(() {
        _selectedFileName = file.name;
      });

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            isEn
                ? 'File attached: ${file.name}'
                : 'Berkas terlampir: ${file.name}',
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            isEn
                ? 'Failed to open device file picker: $e'
                : 'Gagal membuka pemilih berkas perangkat: $e',
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingFile = false);
      }
    }
  }

  void _submitAssignment(
    _MergedCourseItem item,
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
            isEn
                ? 'Please fill in notes, a link, or attach a file first.'
                : 'Isi catatan jawaban, tautan, atau lampirkan berkas terlebih dahulu.',
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      );
      return;
    }

    final firstSubmission = !assignment.isSubmitted;
    final titleId =
        'Mengumpulkan tugas: ${assignment.titleId} (${item.titleId})';
    final titleEn =
        'Submitted assignment: ${assignment.titleEn} (${item.titleEn})';

    HistoryNavigationService.registerTarget(
      titleId: titleId,
      titleEn: titleEn,
      target: HistoryNavigationTarget(
        type: HistoryTargetType.tugasDetail,
        courseCode: item.code,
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
      } else {
        _savedAttachments.remove(assignment.id);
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
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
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

    return Container(
      color: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      child: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('courses').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const TechfiyListSkeleton(itemCount: 4);
          }

          final cloudDocs = snapshot.data?.docs ?? [];
          final mergedCourses = _mergeCourses(cloudDocs);
          _applyInitialSelectionIfNeeded(mergedCourses);

          _MergedCourseItem? activeItem;
          if (_selectedItem != null) {
            activeItem = mergedCourses.firstWhere(
              (c) =>
                  c.code == _selectedItem!.code &&
                  c.titleId == _selectedItem!.titleId,
              orElse: () => _selectedItem!,
            );
          }

          Widget activeView;
          if (activeItem == null) {
            activeView = _buildCourseListOverview(
              courses: mergedCourses,
              isEn: isEn,
              isDark: isDark,
              isMobile: isMobile,
              surfaceColor: surfaceColor,
              borderColor: borderColor,
              titleColor: titleColor,
              subColor: subColor,
            );
          } else if (!activeItem.isBuiltIn) {
            activeView = _buildCloudCourseDetailView(
              item: activeItem,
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
              item: activeItem,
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
              item: activeItem,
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
              item: activeItem,
              course: activeItem.localCourse!,
              isEn: isEn,
              isDark: isDark,
              isMobile: isMobile,
              surfaceColor: surfaceColor,
              borderColor: borderColor,
              titleColor: titleColor,
              subColor: subColor,
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              isMobile ? 16 : 28,
              isMobile ? 16 : 24,
              isMobile ? 16 : 28,
              36,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: activeItem == null ? 980 : 880,
                ),
                child: activeView,
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 1. DAFTAR MATA KULIAH (SINKRON DENGAN FIRESTORE ADMIN)
  // =========================================================================
  Widget _buildCourseListOverview({
    required List<_MergedCourseItem> courses,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    Widget buildCourseCard(_MergedCourseItem item, int index) {
      final local = item.localCourse;
      final totalBab = local?.chapters.length ?? 0;
      final doneBab = local?.completedChaptersCount ?? 0;
      final ratio = totalBab == 0 ? 0.0 : doneBab / totalBab;
      final taskCount = local?.assignments.length ?? 0;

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
              _selectedItem = item;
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
                        ? item.accentColor.withValues(alpha: 0.18)
                        : item.softBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(item.icon, size: 22, color: item.accentColor),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primary.withValues(alpha: 0.16)
                                  : AppColors.tealBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${item.code} � ${item.sks} SKS',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.lecturer,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(
                                fontSize: 11.5,
                                color: subColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isEn ? item.titleEn : item.titleId,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        local != null
                            ? (isEn
                                  ? '$doneBab/$totalBab chapters � $taskCount tasks'
                                  : '$doneBab/$totalBab bab � $taskCount tugas')
                            : (isEn
                                  ? 'Semester ${item.semester} � Synchronized with Academic System'
                                  : 'Semester ${item.semester} � Tersinkronisasi Sistem Akademik'),
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: subColor,
                        ),
                      ),
                      if (local != null) ...[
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
        Row(
          children: [
            Expanded(
              child: Column(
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
                    isEn
                        ? 'Select a course to study chapter modules (+25 XP per chapter) and submit assignments'
                        : 'Pilih mata kuliah untuk mempelajari modul bab (+25 XP otomatis per bab) dan mengumpulkan tugas',
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_done_rounded,
                    size: 14,
                    color: Color(0xFF10B981),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Cloud Sync',
                    style: GoogleFonts.dmSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ...rows,
      ],
    );
  }

  // =========================================================================
  // 1B. DETAIL MATA KULIAH BARU DARI FIRESTORE ADMIN/DOSEN
  // =========================================================================
  Widget _buildCloudCourseDetailView({
    required _MergedCourseItem item,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final docId = item.firestoreDocId!;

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
                onTap: () => setState(() => _selectedItem = null),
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
                    '${item.code} � ${item.sks} SKS � Semester ${item.semester}',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.titleId,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 19 : 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    'Dosen Pengampu: ${item.lecturer}',
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (item.description.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              item.description,
              style: GoogleFonts.dmSans(
                fontSize: 13.5,
                height: 1.5,
                color: subColor,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('courses')
              .doc(docId)
              .collection('chapters')
              .snapshots(),
          builder: (context, chSnap) {
            if (chSnap.connectionState == ConnectionState.waiting &&
                !chSnap.hasData) {
              return const TechfiyListSkeleton(
                itemCount: 2,
                padding: EdgeInsets.zero,
              );
            }

            final chapters = chSnap.data?.docs ?? [];
            if (chapters.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Icon(Icons.menu_book_outlined, size: 34, color: subColor),
                    const SizedBox(height: 10),
                    Text(
                      isEn
                          ? 'No chapter modules uploaded by the lecturer yet.'
                          : 'Belum ada modul bab yang diunggah oleh dosen pengampu mata kuliah ini.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(fontSize: 13.5, color: subColor),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: chapters.map((doc) {
                final d = _docMap(doc);
                final title = (d['title'] ?? 'Modul Bab').toString();
                final summary = (d['summary'] ?? d['content'] ?? '').toString();
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      if (summary.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          summary,
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            height: 1.5,
                            color: subColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // =========================================================================
  // 2. DETAIL MATA KULIAH (TAB MODUL BAB & TAB TUGAS)
  // =========================================================================
  Widget _buildCourseDetailView({
    required _MergedCourseItem item,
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
                onTap: () => setState(() => _selectedItem = null),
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
                    isEn ? item.titleEn : item.titleId,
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
                        ? '${item.lecturer} � $doneBab/$totalBab chapters completed'
                        : '${item.lecturer} � $doneBab/$totalBab bab selesai',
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
                  onTap: () => _openChapterReader(item, course, chapter),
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
                                ? (isDark
                                      ? const Color(0xFF064E3B)
                                      : const Color(0xFFECFDF5))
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
                                    color: Color(0xFF10B981),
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
                        if (!chapter.isRead)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primary.withValues(alpha: 0.18)
                                  : AppColors.tealBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '+25 XP',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.primary,
                              ),
                            ),
                          )
                        else
                          Text(
                            isEn ? 'Read' : 'Selesai',
                            style: GoogleFonts.dmSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF10B981),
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
                                ? (isDark
                                      ? const Color(0xFF064E3B)
                                      : const Color(0xFFECFDF5))
                                : (isDark
                                      ? const Color(0xFF78350F)
                                      : const Color(0xFFFFFBEB)),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            submitted
                                ? Icons.task_alt_rounded
                                : Icons.assignment_outlined,
                            size: 20,
                            color: submitted
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF59E0B),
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
                                ? (isDark
                                      ? const Color(0xFF064E3B)
                                      : const Color(0xFFECFDF5))
                                : (isDark
                                      ? const Color(0xFF78350F)
                                      : const Color(0xFFFFFBEB)),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: submitted
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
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
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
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
  // 3. HALAMAN BACAAN MATERI PENUH (XP OTOMATIS TERCATAT SAAT DIBUKA)
  // =========================================================================
  Widget _buildChapterReaderPage({
    required _MergedCourseItem item,
    required CurriculumChapter chapter,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final courseName = isEn ? item.titleEn : item.titleId;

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
                        ? '$courseName � Chapter Module ${chapter.number} � ${chapter.readMinutes} min read'
                        : '$courseName � Modul Bab ${chapter.number} � ${chapter.readMinutes} mnt baca',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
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
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                      : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: Color(0xFF10B981),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEn
                          ? 'Completed & +25 XP Added Automatically'
                          : 'Materi Dibaca & +25 XP Otomatis Tercatat',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // 4. HALAMAN PENGUMPULAN TUGAS (UNGGAH BERKAS DARI PERANGKAT)
  // =========================================================================
  Widget _buildAssignmentDetailView({
    required _MergedCourseItem item,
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
                    isEn ? item.titleEn : item.titleId,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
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
                          ? (isDark
                                ? const Color(0xFF064E3B)
                                : const Color(0xFFECFDF5))
                          : (isDark
                                ? const Color(0xFF78350F)
                                : const Color(0xFFFFFBEB)),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: submitted
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF59E0B),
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
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF59E0B),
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
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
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
                isEn ? 'Attachment File' : 'Lampiran Berkas dari Perangkat',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickAttachmentFromDevice,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedFileName != null
                          ? AppColors.primary
                          : borderColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (_isPickingFile)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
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
                                  ? 'Select file from device (PDF, DOCX, ZIP, Image)'
                                  : 'Pilih berkas dari perangkat (PDF, DOCX, ZIP, Gambar)'),
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: _selectedFileName != null
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: _selectedFileName != null
                                ? (isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.primary)
                                : subColor,
                          ),
                        ),
                      ),
                      if (_selectedFileName != null)
                        IconButton(
                          onPressed: () =>
                              setState(() => _selectedFileName = null),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: subColor,
                          ),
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
                  onPressed: () => _submitAssignment(item, assignment),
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
                    ? (isDark ? AppColors.darkPrimary : AppColors.primary)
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