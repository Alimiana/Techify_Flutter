class LessonTopic {
  final String id;
  final String titleId;
  final String titleEn;
  final String summaryId;
  final String summaryEn;
  final String contentId;
  final String contentEn;
  final bool isCompleted;

  const LessonTopic({
    required this.id,
    required this.titleId,
    required this.titleEn,
    required this.summaryId,
    required this.summaryEn,
    required this.contentId,
    required this.contentEn,
    this.isCompleted = false,
  });

  LessonTopic copyWith({
    String? id,
    String? titleId,
    String? titleEn,
    String? summaryId,
    String? summaryEn,
    String? contentId,
    String? contentEn,
    bool? isCompleted,
  }) {
    return LessonTopic(
      id: id ?? this.id,
      titleId: titleId ?? this.titleId,
      titleEn: titleEn ?? this.titleEn,
      summaryId: summaryId ?? this.summaryId,
      summaryEn: summaryEn ?? this.summaryEn,
      contentId: contentId ?? this.contentId,
      contentEn: contentEn ?? this.contentEn,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titleId': titleId,
      'titleEn': titleEn,
      'summaryId': summaryId,
      'summaryEn': summaryEn,
      'contentId': contentId,
      'contentEn': contentEn,
      'isCompleted': isCompleted,
    };
  }

  factory LessonTopic.fromMap(Map<String, dynamic> map) {
    return LessonTopic(
      id: (map['id'] ?? '').toString(),
      titleId: (map['titleId'] ?? '').toString(),
      titleEn: (map['titleEn'] ?? '').toString(),
      summaryId: (map['summaryId'] ?? '').toString(),
      summaryEn: (map['summaryEn'] ?? '').toString(),
      contentId: (map['contentId'] ?? '').toString(),
      contentEn: (map['contentEn'] ?? '').toString(),
      isCompleted: map['isCompleted'] == true,
    );
  }
}

class CourseChapter {
  final String id;
  final String courseCode;
  final int chapterNumber;
  final String titleId;
  final String titleEn;
  final List<LessonTopic> topics;

  const CourseChapter({
    required this.id,
    this.courseCode = 'PTI-201',
    required this.chapterNumber,
    required this.titleId,
    required this.titleEn,
    required this.topics,
  });

  int get completedTopicsCount => topics.where((t) => t.isCompleted).length;

  double get completionRatio {
    if (topics.isEmpty) return 0;
    return completedTopicsCount / topics.length;
  }

  CourseChapter copyWith({
    String? id,
    String? courseCode,
    int? chapterNumber,
    String? titleId,
    String? titleEn,
    List<LessonTopic>? topics,
  }) {
    return CourseChapter(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      titleId: titleId ?? this.titleId,
      titleEn: titleEn ?? this.titleEn,
      topics: topics ?? this.topics,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseCode': courseCode,
      'chapterNumber': chapterNumber,
      'titleId': titleId,
      'titleEn': titleEn,
      'topics': topics.map((t) => t.toMap()).toList(),
    };
  }

  factory CourseChapter.fromMap(
    Map<String, dynamic> map, {
    String? fallbackId,
  }) {
    final rawTopics = map['topics'] as List<dynamic>? ?? const [];
    final parsedTopics = rawTopics
        .whereType()
        .map((item) => LessonTopic.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    return CourseChapter(
      id: (map['id'] ?? fallbackId ?? '').toString(),
      courseCode: (map['courseCode'] ?? 'PTI-201').toString(),
      chapterNumber: (map['chapterNumber'] as num?)?.toInt() ?? 1,
      titleId: (map['titleId'] ?? '').toString(),
      titleEn: (map['titleEn'] ?? '').toString(),
      topics: parsedTopics,
    );
  }
}

class QuizQuestion {
  final String id;
  final String questionId;
  final String questionEn;
  final List<String> optionsId;
  final List<String> optionsEn;
  final int correctIndex;
  final String explanationId;
  final String explanationEn;

  const QuizQuestion({
    required this.id,
    required this.questionId,
    required this.questionEn,
    required this.optionsId,
    required this.optionsEn,
    required this.correctIndex,
    required this.explanationId,
    required this.explanationEn,
  });
}

class QuizAttemptResult {
  final String attemptKey;
  final String courseCode;
  final String chapterId;
  final bool isPosttest;
  final List<QuizQuestion> questions;
  final List<int> selectedAnswers;
  final int correctCount;
  final int score;
  final DateTime completedAt;

  const QuizAttemptResult({
    required this.attemptKey,
    required this.courseCode,
    required this.chapterId,
    required this.isPosttest,
    required this.questions,
    required this.selectedAnswers,
    required this.correctCount,
    required this.score,
    required this.completedAt,
  });
}
