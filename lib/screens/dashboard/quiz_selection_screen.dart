import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/initial_data.dart';
import '../../models/course_module.dart';
import '../../models/techfiy_course_meta.dart';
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
  static const Color _emeraldPrimary = Color(0xFF0E7A5F);
  TechfiyCourseMeta? _selectedCourse;

  TechfiyController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    final code = widget.initialCourseCode;
    if (code != null && code.isNotEmpty) {
      final matches = TechfiyCourseMeta.defaultCourses.where(
        (item) => item.code == code,
      );
      if (matches.isNotEmpty) {
        _selectedCourse = matches.first;
      }
    }

    if (_selectedCourse != null && widget.initialChapterNumber != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _selectedCourse == null) return;
        final chapters = c.chaptersForCourse(_selectedCourse!.code);
        final targetChapters = chapters.where(
          (ch) => ch.chapterNumber == widget.initialChapterNumber,
        );
        if (targetChapters.isEmpty) return;

        final chapter = targetChapters.first;
        if (widget.openResultDirectly) {
          final existing = c.getQuizResult(
            isPosttest: widget.isPosttest,
            courseCode: _selectedCourse!.code,
            chapterId: chapter.id,
          );
          if (existing != null) {
            _handleChapterTap(_selectedCourse!, chapter);
          }
        }
      });
    }
  }

  _CourseVisualStyle _courseVisual(String code, bool isDark) {
    switch (code) {
      case 'PTI-201':
        return _CourseVisualStyle(
          icon: Icons.code_rounded,
          iconColor: const Color(0xFF0E7A5F),
          badgeBg: isDark
              ? const Color(0xFF0E7A5F).withValues(alpha: 0.22)
              : const Color(0xFFE6F7F2),
        );
      case 'PTI-204':
        return _CourseVisualStyle(
          icon: Icons.dns_rounded,
          iconColor: const Color(0xFF2563EB),
          badgeBg: isDark
              ? const Color(0xFF2563EB).withValues(alpha: 0.22)
              : const Color(0xFFEFF6FF),
        );
      case 'PTI-302':
        return _CourseVisualStyle(
          icon: Icons.language_rounded,
          iconColor: const Color(0xFFD97706),
          badgeBg: isDark
              ? const Color(0xFFD97706).withValues(alpha: 0.22)
              : const Color(0xFFFEF3C7),
        );
      case 'PTI-102':
        return _CourseVisualStyle(
          icon: Icons.memory_rounded,
          iconColor: const Color(0xFF059669),
          badgeBg: isDark
              ? const Color(0xFF059669).withValues(alpha: 0.22)
              : const Color(0xFFECFDF5),
        );
      case 'PTI-210':
        return _CourseVisualStyle(
          icon: Icons.palette_outlined,
          iconColor: const Color(0xFFE11D48),
          badgeBg: isDark
              ? const Color(0xFFE11D48).withValues(alpha: 0.22)
              : const Color(0xFFFFF1F2),
        );
      case 'PTI-305':
      default:
        return _CourseVisualStyle(
          icon: Icons.layers_outlined,
          iconColor: const Color(0xFF7C3AED),
          badgeBg: isDark
              ? const Color(0xFF7C3AED).withValues(alpha: 0.22)
              : const Color(0xFFF5F3FF),
        );
    }
  }

  void _handleChapterTap(TechfiyCourseMeta course, CourseChapter chapter) {
    final existingResult = c.getQuizResult(
      isPosttest: widget.isPosttest,
      courseCode: course.code,
      chapterId: chapter.id,
    );

    if (existingResult != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _QuizResultReviewScreen(
            controller: c,
            course: course,
            chapter: chapter,
            result: existingResult,
          ),
        ),
      );
      return;
    }

    final questions = InitialTechfiyData.generateChapterQuestions(
      courseCode: course.code,
      courseNameId: course.nameId,
      courseNameEn: course.nameEn,
      chapter: chapter,
      isPosttest: widget.isPosttest,
    );

    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => _QuizAttemptScreen(
              controller: c,
              course: course,
              chapter: chapter,
              isPosttest: widget.isPosttest,
              questions: questions,
            ),
          ),
        )
        .then((_) => setState(() {}));
  }

  Widget _buildSquareBackButton({
    required VoidCallback onTap,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
  }) {
    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            Icons.arrow_back_rounded,
            size: 18,
            color: titleColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor =
        isDark ? AppColors.darkTextPrimary : const Color(0xFF0F172A);
    final subColor =
        isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B);

    final title = widget.isPosttest ? 'Posttest' : 'Pretest';
    final xpLabel = widget.isPosttest ? '+60 XP' : '+40 XP';
    final courses = TechfiyCourseMeta.defaultCourses;

    if (_selectedCourse != null) {
      final course = _selectedCourse!;
      final chapters = c.chaptersForCourse(course.code);
      final visual = _courseVisual(course.code, isDark);

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSquareBackButton(
                      onTap: () {
                        if (widget.initialCourseCode != null) {
                          widget.onBack();
                        } else {
                          setState(() => _selectedCourse = null);
                        }
                      },
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      titleColor: titleColor,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$title • ${course.code}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            c.t(
                              '${course.nameId} • 25 Soal Pilihan Ganda (1x Pengerjaan)',
                              '${course.nameEn} • 25 Multiple-Choice Questions (1 Attempt Only)',
                            ),
                            style: GoogleFonts.dmSans(
                              fontSize: 12.5,
                              height: 1.35,
                              color: subColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ...chapters.map((chapter) {
                  final result = c.getQuizResult(
                    isPosttest: widget.isPosttest,
                    courseCode: course.code,
                    chapterId: chapter.id,
                  );
                  final isDone = result != null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isDone ? _emeraldPrimary : borderColor,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _handleChapterTap(course, chapter),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? _emeraldPrimary.withValues(alpha: 0.14)
                                      : visual.badgeBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isDone
                                      ? Icons.verified_rounded
                                      : Icons.quiz_outlined,
                                  color: isDone
                                      ? _emeraldPrimary
                                      : visual.iconColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isDone
                                          ? c.t(
                                              'Selesai  •  Nilai ${result.score}/100',
                                              'Completed  •  Score ${result.score}/100',
                                            )
                                          : 'Bab ${chapter.chapterNumber}  •  25 Soal  •  $xpLabel',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDone
                                            ? _emeraldPrimary
                                            : visual.iconColor,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      c.t(chapter.titleId, chapter.titleEn),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isDone
                                          ? c.t(
                                              'Benar ${result.correctCount}/25 soal • Ketuk untuk lihat pembahasan',
                                              '${result.correctCount}/25 correct • Tap to review explanation',
                                            )
                                          : c.t(
                                              'Hanya 1x kesempatan pengerjaan',
                                              'Single attempt only',
                                            ),
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        color: subColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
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
            ),
          ),
        ),
      );
    }

    final subtitleText = widget.isPosttest
        ? c.t(
            'Pilih mata kuliah dan bab untuk mengevaluasi penguasaan setelah belajar',
            'Select a course and chapter to evaluate mastery after studying',
          )
        : c.t(
            'Pilih mata kuliah dan bab untuk mengukur pemahaman awal',
            'Select a course and chapter to measure initial understanding',
          );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSquareBackButton(
                    onTap: widget.onBack,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    titleColor: titleColor,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitleText,
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            height: 1.35,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ...courses.map((course) {
                final courseChapters = c.chaptersForCourse(course.code);
                final visual = _courseVisual(course.code, isDark);
                final doneCount = courseChapters
                    .where(
                      (ch) =>
                          c.getQuizResult(
                            isPosttest: widget.isPosttest,
                            courseCode: course.code,
                            chapterId: ch.id,
                          ) !=
                          null,
                    )
                    .length;

                final metaLine = doneCount > 0
                    ? '${course.code}  •  ${courseChapters.length} Bab  •  $doneCount/${courseChapters.length} ${c.isEnglish ? 'done' : 'selesai'}'
                    : '${course.code}  •  ${courseChapters.length} Bab';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: borderColor),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _selectedCourse = course),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: visual.badgeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                visual.icon,
                                color: visual.iconColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    metaLine,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: _emeraldPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    c.t(course.nameId, course.nameEn),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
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
          ),
        ),
      ),
    );
  }
}

class _CourseVisualStyle {
  final IconData icon;
  final Color iconColor;
  final Color badgeBg;

  const _CourseVisualStyle({
    required this.icon,
    required this.iconColor,
    required this.badgeBg,
  });
}

class _QuizAttemptScreen extends StatefulWidget {
  final TechfiyController controller;
  final TechfiyCourseMeta course;
  final CourseChapter chapter;
  final bool isPosttest;
  final List<QuizQuestion> questions;

  const _QuizAttemptScreen({
    required this.controller,
    required this.course,
    required this.chapter,
    required this.isPosttest,
    required this.questions,
  });

  @override
  State<_QuizAttemptScreen> createState() => _QuizAttemptScreenState();
}

class _QuizAttemptScreenState extends State<_QuizAttemptScreen> {
  static const Color _emeraldPrimary = Color(0xFF0E7A5F);
  late final List<int?> _selectedAnswers;

  TechfiyController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List<int?>.filled(widget.questions.length, null);
  }

  int get _answeredCount => _selectedAnswers.where((a) => a != null).length;

  void _submitQuiz() {
    if (_answeredCount < widget.questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            c.t(
              'Harap jawab seluruh ${widget.questions.length} soal terlebih dahulu ($_answeredCount/${widget.questions.length} terjawab).',
              'Please answer all ${widget.questions.length} questions first ($_answeredCount/${widget.questions.length} answered).',
            ),
          ),
        ),
      );
      return;
    }

    final finalAnswers = _selectedAnswers.map((e) => e ?? 0).toList();
    final xpReward = widget.isPosttest ? 60 : 40;

    c.submitQuizAttempt(
      isPosttest: widget.isPosttest,
      courseCode: widget.course.code,
      courseNameId: widget.course.nameId,
      courseNameEn: widget.course.nameEn,
      chapter: widget.chapter,
      questions: widget.questions,
      selectedAnswers: finalAnswers,
      xpReward: xpReward,
    );

    final savedResult = c.getQuizResult(
      isPosttest: widget.isPosttest,
      courseCode: widget.course.code,
      chapterId: widget.chapter.id,
    );

    if (savedResult != null && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => _QuizResultReviewScreen(
            controller: c,
            course: widget.course,
            chapter: widget.chapter,
            result: savedResult,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.isPosttest ? 'Posttest' : 'Pretest';
    final letters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      appBar: AppBar(
        title: Text('$label • ${widget.course.code}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              c.t(
                'Terjawab: $_answeredCount/${widget.questions.length} soal • Hanya 1x kesempatan',
                'Answered: $_answeredCount/${widget.questions.length} questions • Single attempt only',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
        itemCount: widget.questions.length,
        itemBuilder: (context, qIndex) {
          final q = widget.questions[qIndex];
          final options = c.isEnglish ? q.optionsEn : q.optionsId;

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.t(q.questionId, q.questionEn),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(options.length, (optIdx) {
                    return RadioListTile<int>(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: _emeraldPrimary,
                      value: optIdx,
                      groupValue: _selectedAnswers[qIndex],
                      onChanged: (val) {
                        setState(() => _selectedAnswers[qIndex] = val);
                      },
                      title: Text(
                        '${letters[optIdx]}. ${options[optIdx]}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _emeraldPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _submitQuiz,
            child: Text(
              c.t(
                'Kirim Jawaban ($_answeredCount/${widget.questions.length})',
                'Submit Answers ($_answeredCount/${widget.questions.length})',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizResultReviewScreen extends StatelessWidget {
  final TechfiyController controller;
  final TechfiyCourseMeta course;
  final CourseChapter chapter;
  final QuizAttemptResult result;

  const _QuizResultReviewScreen({
    required this.controller,
    required this.course,
    required this.chapter,
    required this.result,
  });

  static const Color _emeraldPrimary = Color(0xFF0E7A5F);

  @override
  Widget build(BuildContext context) {
    final label = result.isPosttest ? 'Posttest' : 'Pretest';
    final letters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.t(
            'Hasil & Pembahasan $label',
            '$label Score & Explanation',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _emeraldPrimary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${course.code} • ${controller.t(chapter.titleId, chapter.titleEn)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  controller.t(
                    'Nilai Akhir: ${result.score} / 100',
                    'Final Score: ${result.score} / 100',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.t(
                    'Benar ${result.correctCount} dari ${result.questions.length} soal • Status: Terkunci (Sudah Dikerjakan 1x)',
                    'Correct ${result.correctCount} of ${result.questions.length} questions • Status: Locked (1 Attempt Used)',
                  ),
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(result.questions.length, (i) {
            final q = result.questions[i];
            final userAns = result.selectedAnswers[i];
            final isCorrect = userAns == q.correctIndex;
            final options = controller.isEnglish ? q.optionsEn : q.optionsId;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isCorrect ? Icons.check_circle : Icons.cancel,
                          color: isCorrect ? _emeraldPrimary : Colors.red,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isCorrect
                              ? controller.t('Benar', 'Correct')
                              : controller.t('Kurang Tepat', 'Incorrect'),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: isCorrect ? _emeraldPrimary : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.t(q.questionId, q.questionEn),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.t(
                        'Jawaban Kamu: ${letters[userAns]}. ${options[userAns]}',
                        'Your Answer: ${letters[userAns]}. ${options[userAns]}',
                      ),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isCorrect ? _emeraldPrimary : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.t(
                        'Kunci Jawaban: ${letters[q.correctIndex]}. ${options[q.correctIndex]}',
                        'Correct Answer: ${letters[q.correctIndex]}. ${options[q.correctIndex]}',
                      ),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _emeraldPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Divider(height: 16),
                    Text(
                      controller.t(
                        'Pembahasan: ${q.explanationId}',
                        'Explanation: ${q.explanationEn}',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}