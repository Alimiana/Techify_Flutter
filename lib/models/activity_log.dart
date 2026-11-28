enum ActivityType {
  lessonCompleted,
  chapterAdded,
  discussionPosted,
  profileUpdated,
}

class ActivityLog {
  final String id;
  final ActivityType type;
  final String titleId;
  final String titleEn;
  final String timestampLabel;

  const ActivityLog({
    required this.id,
    required this.type,
    required this.titleId,
    required this.titleEn,
    required this.timestampLabel,
  });

  String localizedTitle({required bool isEnglish}) {
    return isEnglish ? titleEn : titleId;
  }

  ActivityLog copyWith({
    String? id,
    ActivityType? type,
    String? titleId,
    String? titleEn,
    String? timestampLabel,
  }) {
    return ActivityLog(
      id: id ?? this.id,
      type: type ?? this.type,
      titleId: titleId ?? this.titleId,
      titleEn: titleEn ?? this.titleEn,
      timestampLabel: timestampLabel ?? this.timestampLabel,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'titleId': titleId,
      'titleEn': titleEn,
      'timestampLabel': timestampLabel,
    };
  }

  factory ActivityLog.fromMap(Map<String, dynamic> map, {String? fallbackId}) {
    final rawType = (map['type'] ?? ActivityType.lessonCompleted.name).toString();
    final parsedType = ActivityType.values.firstWhere(
      (item) => item.name == rawType,
      orElse: () => ActivityType.lessonCompleted,
    );

    return ActivityLog(
      id: (map['id'] ?? fallbackId ?? '').toString(),
      type: parsedType,
      titleId: (map['titleId'] ?? '').toString(),
      titleEn: (map['titleEn'] ?? '').toString(),
      timestampLabel: (map['timestampLabel'] ?? '').toString(),
    );
  }
}