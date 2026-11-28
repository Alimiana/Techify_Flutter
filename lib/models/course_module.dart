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
  final int chapterNumber;
  final String titleId;
  final String titleEn;
  final List<LessonTopic> topics;

  const CourseChapter({
    required this.id,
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
    int? chapterNumber,
    String? titleId,
    String? titleEn,
    List<LessonTopic>? topics,
  }) {
    return CourseChapter(
      id: id ?? this.id,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      titleId: titleId ?? this.titleId,
      titleEn: titleEn ?? this.titleEn,
      topics: topics ?? this.topics,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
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
        .where((item) => item is Map)
        .map(
          (item) => LessonTopic.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();

    return CourseChapter(
      id: (map['id'] ?? fallbackId ?? '').toString(),
      chapterNumber: (map['chapterNumber'] as num?)?.toInt() ?? 1,
      titleId: (map['titleId'] ?? '').toString(),
      titleEn: (map['titleEn'] ?? '').toString(),
      topics: parsedTopics,
    );
  }
}
