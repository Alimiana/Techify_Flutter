import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/curriculum_data.dart';
import '../../state/history_navigation_service.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

class QuizSelectionScreen extends StatefulWidget {
  final TechfiyController controller;
  final bool isPosttest;
  final VoidCallback onBack;
  final String? initialCourseCode;
  final int? initialChapterNumber;
  final bool openResultDirectly;

  const QuizSelectionScreen({
    super.key,
    required this.controller,
    required this.isPosttest,
    required this.onBack,
    this.initialCourseCode,
    this.initialChapterNumber,
    this.openResultDirectly = false,
  });

  @override
  State<QuizSelectionScreen> createState() => _QuizSelectionScreenState();
}

class _QuizSelectionScreenState extends State<QuizSelectionScreen> {
  CurriculumCourse? _selectedCourse;
  CurriculumChapter? _activeChapter;
  int _currentQuestionIndex = 0;
  final Map<int, int> _selectedAnswers = <int, int>{};
  QuizAttemptRecord? _completedRecord;

  @override
  void initState() {
    super.initState();
    _initDeepLinkIfNeeded();
  }

  void _initDeepLinkIfNeeded() {
    if (!widget.openResultDirectly) return;

    final courses = CurriculumRepository.courses;
    if (courses.isEmpty) return;

    final course = courses.firstWhere(
      (c) =>
          widget.initialCourseCode != null &&
          c.code.toLowerCase() == widget.initialCourseCode!.toLowerCase(),
      orElse: () => courses.first,
    );

    final chapterNum = widget.initialChapterNumber ?? 1;
    final chapter = course.chapters.firstWhere(
      (ch) => ch.number == chapterNum,
      orElse: () => course.chapters.first,
    );

    _selectedCourse = course;
    _activeChapter = chapter;

    // Ambil hasil kuis terakhir jika sudah pernah dikerjakan di sesi ini,
    // atau tampilkan rekap hasil akhir bab tersebut jika dari riwayat awal.
    final saved = HistoryNavigationService.getQuizAttempt(
      isPosttest: widget.isPosttest,
      courseCode: course.code,
      chapterNumber: chapter.number,
    );

    if (saved != null) {
      _completedRecord = saved;
    } else {
      final questions = _buildQuestionsForChapter(
        course,
        chapter,
        widget.controller.isEnglish,
      );
      final reviews = List.generate(questions.length, (i) {
        final q = questions[i];
        return QuizQuestionReview(
          question: q.question,
          options: q.options,
          correctIndex: q.correctIndex,
          selectedIndex: q.correctIndex,
          explanation: q.explanation,
        );
      });
      _completedRecord = QuizAttemptRecord(
        isPosttest: widget.isPosttest,
        courseCode: course.code,
        courseTitleId: course.titleId,
        courseTitleEn: course.titleEn,
        chapterNumber: chapter.number,
        chapterTitleId: chapter.titleId,
        chapterTitleEn: chapter.titleEn,
        score: 100,
        correctCount: questions.length,
        totalQuestions: questions.length,
        xpEarned: widget.isPosttest ? 40 : 30,
        reviews: reviews,
      );
    }
  }

  List<_QuizQuestionItem> _buildQuestionsForChapter(
    CurriculumCourse course,
    CurriculumChapter chapter,
    bool isEn,
  ) {
    final otherChapters = course.chapters
        .where((ch) => ch.number != chapter.number)
        .toList();
    final distractor1 = otherChapters.isNotEmpty
        ? (isEn ? otherChapters[0].titleEn : otherChapters[0].titleId)
        : (isEn ? 'Unstructured Data Modeling' : 'Pemodelan Tidak Terstruktur');
    final distractor2 = otherChapters.length > 1
        ? (isEn ? otherChapters[1].titleEn : otherChapters[1].titleId)
        : (isEn ? 'Manual Sequential Execution' : 'Eksekusi Sekuensial Manual');

    if (isEn) {
      return [
        _QuizQuestionItem(
          question:
              'What is the main focus of Chapter ${chapter.number} (${chapter.titleEn}) in ${course.titleEn}?',
          options: [
            chapter.summaryEn,
            'Configuring hardware BIOS firmware exclusively without software abstraction.',
            'Replacing all ${course.titleEn} principles with static spreadsheet macros.',
            'Disabling validation and modular architecture across the entire system.',
          ],
          correctIndex: 0,
          explanation:
              'Chapter ${chapter.number} focuses on: ${chapter.summaryEn}',
        ),
        _QuizQuestionItem(
          question:
              'Which topic directly corresponds to ${course.code} Chapter ${chapter.number}?',
          options: [
            distractor1,
            chapter.titleEn,
            distractor2,
            'Legacy Analog Signal Modulation',
          ],
          correctIndex: 1,
          explanation:
              '${chapter.titleEn} is the core topic studied in Chapter ${chapter.number} of ${course.titleEn}.',
        ),
        _QuizQuestionItem(
          question:
              'Why is applying the concepts in ${chapter.titleEn} important during implementation?',
          options: [
            'To make the codebase harder to maintain and test.',
            'To eliminate the need for documentation and design review.',
            'To ensure structured, reliable, and scalable system behavior according to ${course.titleEn} standards.',
            'To bypass all data integrity and security checks.',
          ],
          correctIndex: 2,
          explanation:
              'Applying ${chapter.titleEn} ensures structured, maintainable, and reliable engineering outcomes.',
        ),
      ];
    }

    return [
      _QuizQuestionItem(
        question:
            'Apa fokus utama pembahasan pada Bab ${chapter.number} (${chapter.titleId}) dalam mata kuliah ${course.titleId}?',
        options: [
          chapter.summaryId,
          'Mengonfigurasi BIOS perangkat keras secara manual tanpa abstraksi perangkat lunak.',
          'Mengganti seluruh prinsip ${course.titleId} dengan makro lembar kerja statis.',
          'Menonaktifkan seluruh mekanisme validasi dan struktur modular pada sistem.',
        ],
        correctIndex: 0,
        explanation:
            'Inti pembelajaran Bab ${chapter.number} adalah: ${chapter.summaryId}',
      ),
      _QuizQuestionItem(
        question:
            'Manakah topik yang sesuai dengan materi ${course.code} Bab ${chapter.number}?',
        options: [
          distractor1,
          chapter.titleId,
          distractor2,
          'Modulasi Sinyal Analog Konvensional',
        ],
        correctIndex: 1,
        explanation:
            '${chapter.titleId} merupakan pokok bahasan utama pada Bab ${chapter.number} ${course.titleId}.',
      ),
      _QuizQuestionItem(
        question:
            'Mengapa penerapan konsep pada ${chapter.titleId} penting dalam pengembangan sistem?',
        options: [
          'Agar struktur program menjadi lebih sulit diuji dan dipelihara.',
          'Untuk menghilangkan kebutuhan perancangan arsitektur sistem.',
          'Untuk menjamin keteraturan, keandalan, serta efisiensi solusi sesuai kaidah ${course.titleId}.',
          'Untuk melewati seluruh pemeriksaan integritas dan validasi data.',
        ],
        correctIndex: 2,
        explanation:
            'Penerapan ${chapter.titleId} menjaga keteraturan, keandalan, dan kualitas implementasi.',
      ),
    ];
  }

  void _startChapterQuiz(CurriculumCourse course, CurriculumChapter chapter) {
    setState(() {
      _selectedCourse = course;
      _activeChapter = chapter;
      _currentQuestionIndex = 0;
      _selectedAnswers.clear();
      _completedRecord = null;
    });
  }

  void _finishQuiz(
    CurriculumCourse course,
    CurriculumChapter chapter,
    List<_QuizQuestionItem> questions,
  ) {
    final isEn = widget.controller.isEnglish;
    int correct = 0;
    final reviews = <QuizQuestionReview>[];

    for (int i = 0; i < questions.length; i++) {
      final q = questions[i];
      final chosen = _selectedAnswers[i] ?? -1;
      if (chosen == q.correctIndex) correct++;
      reviews.add(
        QuizQuestionReview(
          question: q.question,
          options: q.options,
          correctIndex: q.correctIndex,
          selectedIndex: chosen,
          explanation: q.explanation,
        ),
      );
    }

    final score = ((correct / questions.length) * 100).round();
    final xpEarned = widget.isPosttest ? 40 : 30;
    final testLabelId = widget.isPosttest ? 'Posttest' : 'Pretest';
    final testLabelEn = widget.isPosttest ? 'Posttest' : 'Pretest';

    final titleId =
        'Menyelesaikan $testLabelId Bab ${chapter.number}: ${chapter.titleId} (${course.titleId})';
    final titleEn =
        'Completed $testLabelEn Chapter ${chapter.number}: ${chapter.titleEn} (${course.titleEn})';

    final record = QuizAttemptRecord(
      isPosttest: widget.isPosttest,
      courseCode: course.code,
      courseTitleId: course.titleId,
      courseTitleEn: course.titleEn,
      chapterNumber: chapter.number,
      chapterTitleId: chapter.titleId,
      chapterTitleEn: chapter.titleEn,
      score: score,
      correctCount: correct,
      totalQuestions: questions.length,
      xpEarned: xpEarned,
      reviews: reviews,
    );

    HistoryNavigationService.saveQuizAttempt(
      titleId: titleId,
      titleEn: titleEn,
      record: record,
    );

    widget.controller.addXp(xpEarned, titleId: titleId, titleEn: titleEn);

    setState(() {
      _completedRecord = record;
    });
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
    if (_completedRecord != null) {
      activeView = _buildResultView(
        record: _completedRecord!,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else if (_selectedCourse != null && _activeChapter != null) {
      activeView = _buildQuestionRunnerView(
        course: _selectedCourse!,
        chapter: _activeChapter!,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else if (_selectedCourse != null) {
      activeView = _buildChapterSelectionView(
        course: _selectedCourse!,
        isEn: isEn,
        isDark: isDark,
        isMobile: isMobile,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        titleColor: titleColor,
        subColor: subColor,
      );
    } else {
      activeView = _buildCourseSelectionView(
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
            constraints: const BoxConstraints(maxWidth: 880),
            child: activeView,
          ),
        ),
      ),
    );
  }

  // 1. Pilih Mata Kuliah
  Widget _buildCourseSelectionView({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final courses = CurriculumRepository.courses;
    final label = widget.isPosttest ? 'Posttest' : 'Pretest';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _BackSquareButton(
              surfaceColor: surfaceColor,
              borderColor: borderColor,
              iconColor: titleColor,
              onTap: widget.onBack,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 20 : 23,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.isPosttest
                        ? (isEn
                              ? 'Select a course and chapter to evaluate mastery after studying'
                              : 'Pilih mata kuliah dan bab untuk evaluasi akhir setelah belajar')
                        : (isEn
                              ? 'Select a course and chapter to measure initial understanding'
                              : 'Pilih mata kuliah dan bab untuk mengukur pemahaman awal'),
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ...courses.map((course) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: borderColor),
              ),
              child: InkWell(
                onTap: () => setState(() => _selectedCourse = course),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark
                              ? course.accentColor.withValues(alpha: 0.18)
                              : course.softBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          course.icon,
                          size: 21,
                          color: course.accentColor,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${course.code} · ${course.chapters.length} Bab',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isEn ? course.titleEn : course.titleId,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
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

  // 2. Pilih Bab
  Widget _buildChapterSelectionView({
    required CurriculumCourse course,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final label = widget.isPosttest ? 'Posttest' : 'Pretest';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _BackSquareButton(
              surfaceColor: surfaceColor,
              borderColor: borderColor,
              iconColor: titleColor,
              onTap: () => setState(() => _selectedCourse = null),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label · ${course.code}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn ? course.titleEn : course.titleId,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 19 : 22,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ...course.chapters.map((chapter) {
          final previousRecord = HistoryNavigationService.getQuizAttempt(
            isPosttest: widget.isPosttest,
            courseCode: course.code,
            chapterNumber: chapter.number,
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: borderColor),
              ),
              child: InkWell(
                onTap: () => _startChapterQuiz(course, chapter),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.primary.withValues(alpha: 0.16)
                              : const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            '${chapter.number}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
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
                              previousRecord != null
                                  ? (isEn
                                        ? 'Completed · Last Score: ${previousRecord.score}'
                                        : 'Selesai · Skor Terakhir: ${previousRecord.score}')
                                  : (isEn
                                        ? '3 questions · +${widget.isPosttest ? 40 : 30} XP'
                                        : '3 soal · +${widget.isPosttest ? 40 : 30} XP'),
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                fontWeight: previousRecord != null
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: previousRecord != null
                                    ? AppColors.primary
                                    : subColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isEn ? 'Start' : 'Mulai',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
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

  // 3. Pengerjaan Soal Kuis
  Widget _buildQuestionRunnerView({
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
    final questions = _buildQuestionsForChapter(course, chapter, isEn);
    final q = questions[_currentQuestionIndex];
    final chosen = _selectedAnswers[_currentQuestionIndex];
    final isLast = _currentQuestionIndex == questions.length - 1;
    final label = widget.isPosttest ? 'Posttest' : 'Pretest';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _BackSquareButton(
              surfaceColor: surfaceColor,
              borderColor: borderColor,
              iconColor: titleColor,
              onTap: () => setState(() => _activeChapter = null),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label · ${isEn ? course.titleEn : course.titleId}',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    isEn
                        ? 'Chapter ${chapter.number}: ${chapter.titleEn}'
                        : 'Bab ${chapter.number}: ${chapter.titleId}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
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
          padding: EdgeInsets.all(isMobile ? 18 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEn
                        ? 'Question ${_currentQuestionIndex + 1} of ${questions.length}'
                        : 'Soal ${_currentQuestionIndex + 1} dari ${questions.length}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    '${(((_currentQuestionIndex + 1) / questions.length) * 100).round()}%',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: subColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / questions.length,
                  minHeight: 6,
                  backgroundColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                q.question,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(q.options.length, (idx) {
                final selected = chosen == idx;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: selected
                        ? (isDark
                              ? AppColors.primary.withValues(alpha: 0.2)
                              : const Color(0xFFF0FDFA))
                        : (isDark
                              ? AppColors.darkSurfaceElevated
                              : const Color(0xFFF8FAFC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: selected ? AppColors.primary : borderColor,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedAnswers[_currentQuestionIndex] = idx;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  String.fromCharCode(65 + idx),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected ? Colors.white : subColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                q.options[idx],
                                style: GoogleFonts.dmSans(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: titleColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (_currentQuestionIndex > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _currentQuestionIndex--);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          isEn ? 'Previous' : 'Sebelumnya',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                      ),
                    ),
                  if (_currentQuestionIndex > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: chosen == null
                          ? null
                          : () {
                              if (isLast) {
                                _finishQuiz(course, chapter, questions);
                              } else {
                                setState(() => _currentQuestionIndex++);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isLast
                            ? (isEn
                                  ? 'Finish & View Result'
                                  : 'Selesai & Lihat Hasil')
                            : (isEn ? 'Next Question' : 'Soal Berikutnya'),
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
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

  // 4. Halaman Akhir / Hasil Kuis (Dibuka langsung dari Riwayat maupun setelah selesai kuis)
  Widget _buildResultView({
    required QuizAttemptRecord record,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final testLabel = record.isPosttest ? 'Posttest' : 'Pretest';
    final courseName = isEn ? record.courseTitleEn : record.courseTitleId;
    final chapterName = isEn ? record.chapterTitleEn : record.chapterTitleId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _BackSquareButton(
              surfaceColor: surfaceColor,
              borderColor: borderColor,
              iconColor: titleColor,
              onTap: () {
                if (widget.openResultDirectly) {
                  widget.onBack();
                } else {
                  setState(() {
                    _completedRecord = null;
                    _activeChapter = null;
                  });
                }
              },
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn
                        ? '$testLabel Result · $courseName'
                        : 'Hasil $testLabel · $courseName',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn
                        ? 'Chapter ${record.chapterNumber}: $chapterName'
                        : 'Bab ${record.chapterNumber}: $chapterName',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 18.5 : 21,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Kartu Ringkasan Skor Akhir
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 18 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF6EE7B7)),
                ),
                child: Text(
                  isEn
                      ? '$testLabel Completed · +${record.xpEarned} XP'
                      : '$testLabel Selesai · +${record.xpEarned} XP',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF047857),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${record.score}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              Text(
                isEn
                    ? 'Answered ${record.correctCount} of ${record.totalQuestions} questions correctly'
                    : 'Menjawab benar ${record.correctCount} dari ${record.totalQuestions} soal',
                style: GoogleFonts.dmSans(fontSize: 13.5, color: subColor),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (_selectedCourse != null && _activeChapter != null) {
                          _startChapterQuiz(_selectedCourse!, _activeChapter!);
                        }
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      label: Text(
                        isEn ? 'Retake Quiz' : 'Ulangi $testLabel',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: widget.onBack,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isEn ? 'Back to Home' : 'Kembali ke Beranda',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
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

        // Pembahasan Jawaban Bab Ini
        Text(
          isEn ? 'Answer Review' : 'Pembahasan Hasil Jawaban',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(record.reviews.length, (i) {
          final rev = record.reviews[i];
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
                Row(
                  children: [
                    Text(
                      isEn ? 'Question ${i + 1}' : 'Soal ${i + 1}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: rev.isCorrect
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFFF1F2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        rev.isCorrect
                            ? (isEn ? 'Correct' : 'Benar')
                            : (isEn ? 'Incorrect' : 'Kurang Tepat'),
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: rev.isCorrect
                              ? const Color(0xFF047857)
                              : const Color(0xFFE11D48),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  rev.question,
                  style: GoogleFonts.dmSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    rev.explanation,
                    style: GoogleFonts.dmSans(
                      fontSize: 12.5,
                      height: 1.45,
                      color: subColor,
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

class _QuizQuestionItem {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const _QuizQuestionItem({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class _BackSquareButton extends StatelessWidget {
  final Color surfaceColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _BackSquareButton({
    required this.surfaceColor,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Icon(Icons.arrow_back_rounded, size: 18, color: iconColor),
          ),
        ),
      ),
    );
  }
}
