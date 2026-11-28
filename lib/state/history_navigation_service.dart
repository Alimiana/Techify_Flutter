import '../data/curriculum_data.dart';
import '../models/activity_log.dart';
import '../models/techfiy_course_meta.dart';

enum HistoryTargetType {
  pretestResult,
  posttestResult,
  materiChapter,
  tugasDetail,
  videoYoutube,
  presensiHistory,
  discussion,
  xpOverview,
}

class QuizQuestionReview {
  final String question;
  final List<String> options;
  final int correctIndex;
  final int selectedIndex;
  final String explanation;

  const QuizQuestionReview({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.selectedIndex,
    required this.explanation,
  });

  bool get isCorrect => selectedIndex == correctIndex;
}

class QuizAttemptRecord {
  final bool isPosttest;
  final String courseCode;
  final String courseTitleId;
  final String courseTitleEn;
  final int chapterNumber;
  final String chapterTitleId;
  final String chapterTitleEn;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final int xpEarned;
  final List<QuizQuestionReview> reviews;

  const QuizAttemptRecord({
    required this.isPosttest,
    required this.courseCode,
    required this.courseTitleId,
    required this.courseTitleEn,
    required this.chapterNumber,
    required this.chapterTitleId,
    required this.chapterTitleEn,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.xpEarned,
    required this.reviews,
  });
}

class HistoryNavigationTarget {
  final HistoryTargetType type;
  final String? courseCode;
  final int? chapterNumber;
  final String? youtubeUrl;

  const HistoryNavigationTarget({
    required this.type,
    this.courseCode,
    this.chapterNumber,
    this.youtubeUrl,
  });
}

class HistoryNavigationService {
  HistoryNavigationService._();

  static final Map<String, HistoryNavigationTarget> _targetsByTitle =
      <String, HistoryNavigationTarget>{};

  static final Map<String, QuizAttemptRecord> _quizResultsByKey =
      <String, QuizAttemptRecord>{};

  static String _quizKey({
    required bool isPosttest,
    required String courseCode,
    required int chapterNumber,
  }) {
    return '${isPosttest ? 'post' : 'pre'}_${courseCode.trim()}_bab_$chapterNumber';
  }

  static void registerTarget({
    required String titleId,
    required String titleEn,
    required HistoryNavigationTarget target,
  }) {
    _targetsByTitle[titleId.trim().toLowerCase()] = target;
    _targetsByTitle[titleEn.trim().toLowerCase()] = target;
  }

  static void saveQuizAttempt({
    required String titleId,
    required String titleEn,
    required QuizAttemptRecord record,
  }) {
    final key = _quizKey(
      isPosttest: record.isPosttest,
      courseCode: record.courseCode,
      chapterNumber: record.chapterNumber,
    );
    _quizResultsByKey[key] = record;

    registerTarget(
      titleId: titleId,
      titleEn: titleEn,
      target: HistoryNavigationTarget(
        type: record.isPosttest
            ? HistoryTargetType.posttestResult
            : HistoryTargetType.pretestResult,
        courseCode: record.courseCode,
        chapterNumber: record.chapterNumber,
      ),
    );
  }

  static QuizAttemptRecord? getQuizAttempt({
    required bool isPosttest,
    required String courseCode,
    required int chapterNumber,
  }) {
    final key = _quizKey(
      isPosttest: isPosttest,
      courseCode: courseCode,
      chapterNumber: chapterNumber,
    );
    return _quizResultsByKey[key];
  }

  static String buildDefaultYoutubeUrl(
    CurriculumCourse course,
    CurriculumChapter chapter,
  ) {
    final query = Uri.encodeComponent(
      '${course.titleId} ${chapter.titleId} tutorial kuliah indonesia',
    );
    return 'https://www.youtube.com/results?search_query=$query';
  }

  /// Mencocokkan ActivityLog ke tujuan halaman akhir yang tepat
  static HistoryNavigationTarget resolve(
    ActivityLog item, {
    required bool isEnglish,
    Map<String, String> customYoutubeUrls = const {},
  }) {
    final keyId = item.titleId.trim().toLowerCase();
    final keyEn = item.titleEn.trim().toLowerCase();

    if (_targetsByTitle.containsKey(keyId)) {
      return _targetsByTitle[keyId]!;
    }
    if (_targetsByTitle.containsKey(keyEn)) {
      return _targetsByTitle[keyEn]!;
    }

    // Fallback cerdas untuk riwayat bawaan / sebelum sesi ini
    final rawText = '${item.titleId} ${item.titleEn} ${item.timestampLabel}'
        .toLowerCase();

    final matchedCourse = _matchCurriculumCourse(rawText);
    final matchedMeta = _matchCourseMeta(rawText, matchedCourse);
    final chapterNum = _extractChapterNumber(rawText) ?? 1;

    if (rawText.contains('posttest') || rawText.contains('post-test')) {
      return HistoryNavigationTarget(
        type: HistoryTargetType.posttestResult,
        courseCode: matchedCourse.code,
        chapterNumber: chapterNum,
      );
    }

    if (rawText.contains('pretest') || rawText.contains('pre-test')) {
      return HistoryNavigationTarget(
        type: HistoryTargetType.pretestResult,
        courseCode: matchedCourse.code,
        chapterNumber: chapterNum,
      );
    }

    if (rawText.contains('video') || rawText.contains('youtube')) {
      final chapter = matchedCourse.chapters.firstWhere(
        (ch) => ch.number == chapterNum,
        orElse: () => matchedCourse.chapters.first,
      );
      final customKey = '${matchedCourse.code.trim()}_bab_${chapter.number}';
      final customUrl = customYoutubeUrls[customKey];
      final url = (customUrl != null && customUrl.trim().isNotEmpty)
          ? customUrl.trim()
          : buildDefaultYoutubeUrl(matchedCourse, chapter);

      return HistoryNavigationTarget(
        type: HistoryTargetType.videoYoutube,
        courseCode: matchedCourse.code,
        chapterNumber: chapter.number,
        youtubeUrl: url,
      );
    }

    if (rawText.contains('presensi') ||
        rawText.contains('kehadiran') ||
        rawText.contains('qr') ||
        rawText.contains('hadir')) {
      return HistoryNavigationTarget(
        type: HistoryTargetType.presensiHistory,
        courseCode: matchedMeta.code,
      );
    }

    if (rawText.contains('tugas') || rawText.contains('assignment')) {
      return HistoryNavigationTarget(
        type: HistoryTargetType.tugasDetail,
        courseCode: matchedCourse.code,
      );
    }

    if (rawText.contains('diskusi') ||
        rawText.contains('topik') ||
        rawText.contains('forum')) {
      return const HistoryNavigationTarget(type: HistoryTargetType.discussion);
    }

    if (rawText.contains('check-in') || rawText.contains('level')) {
      return const HistoryNavigationTarget(type: HistoryTargetType.xpOverview);
    }

    // Default: Modul / Materi Bab -> langsung masuk ke halaman bacaan bab tersebut
    return HistoryNavigationTarget(
      type: HistoryTargetType.materiChapter,
      courseCode: matchedCourse.code,
      chapterNumber: chapterNum,
    );
  }

  static int? _extractChapterNumber(String text) {
    final match = RegExp(r'(?:bab|chapter)\s*(\d+)').firstMatch(text);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '');
    }
    return null;
  }

  static CurriculumCourse _matchCurriculumCourse(String text) {
    final courses = CurriculumRepository.courses;
    for (final c in courses) {
      if (text.contains(c.code.toLowerCase()) ||
          text.contains(c.titleId.toLowerCase()) ||
          text.contains(c.titleEn.toLowerCase())) {
        return c;
      }
    }

    if (text.contains('basis data') ||
        text.contains('basdat') ||
        text.contains('sql')) {
      return courses.firstWhere(
        (c) => c.titleId.toLowerCase().contains('basis data'),
        orElse: () => courses.first,
      );
    }
    if (text.contains('jaringan') || text.contains('jarkom')) {
      return courses.firstWhere(
        (c) => c.titleId.toLowerCase().contains('jaringan'),
        orElse: () => courses.first,
      );
    }
    if (text.contains('algoritma') || text.contains('struktur data')) {
      return courses.firstWhere(
        (c) => c.titleId.toLowerCase().contains('algoritma'),
        orElse: () => courses.first,
      );
    }
    if (text.contains('perangkat lunak') ||
        text.contains('rpl') ||
        text.contains('pemodelan')) {
      return courses.firstWhere(
        (c) =>
            c.titleId.toLowerCase().contains('perangkat lunak') ||
            c.titleId.toLowerCase().contains('pemodelan'),
        orElse: () => courses.first,
      );
    }
    if (text.contains('sistem operasi')) {
      return courses.firstWhere(
        (c) => c.titleId.toLowerCase().contains('sistem operasi'),
        orElse: () => courses.first,
      );
    }

    return courses.first;
  }

  static TechfiyCourseMeta _matchCourseMeta(
    String text,
    CurriculumCourse fallbackCurriculum,
  ) {
    final metas = TechfiyCourseMeta.defaultCourses;
    for (final m in metas) {
      if (text.contains(m.code.toLowerCase()) ||
          text.contains(m.nameId.toLowerCase()) ||
          text.contains(m.nameEn.toLowerCase())) {
        return m;
      }
    }
    for (final m in metas) {
      if (m.code.toLowerCase() == fallbackCurriculum.code.toLowerCase() ||
          m.nameId.toLowerCase() == fallbackCurriculum.titleId.toLowerCase()) {
        return m;
      }
    }
    return metas.first;
  }
}
