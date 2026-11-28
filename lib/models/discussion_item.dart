class DiscussionReply {
  final String id;
  final String authorName;
  final String authorRoleLabel;
  final String message;
  final String createdAtLabel;

  const DiscussionReply({
    required this.id,
    required this.authorName,
    required this.authorRoleLabel,
    required this.message,
    required this.createdAtLabel,
  });

  DiscussionReply copyWith({
    String? id,
    String? authorName,
    String? authorRoleLabel,
    String? message,
    String? createdAtLabel,
  }) {
    return DiscussionReply(
      id: id ?? this.id,
      authorName: authorName ?? this.authorName,
      authorRoleLabel: authorRoleLabel ?? this.authorRoleLabel,
      message: message ?? this.message,
      createdAtLabel: createdAtLabel ?? this.createdAtLabel,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorName': authorName,
      'authorRoleLabel': authorRoleLabel,
      'message': message,
      'createdAtLabel': createdAtLabel,
    };
  }

  factory DiscussionReply.fromMap(Map<String, dynamic> map) {
    return DiscussionReply(
      id: (map['id'] ?? '').toString(),
      authorName: (map['authorName'] ?? '').toString(),
      authorRoleLabel: (map['authorRoleLabel'] ?? '').toString(),
      message: (map['message'] ?? '').toString(),
      createdAtLabel: (map['createdAtLabel'] ?? '').toString(),
    );
  }
}

class DiscussionPost {
  final String id;
  final String authorName;
  final String authorRoleLabel;
  final String title;
  final String message;
  final String createdAtLabel;
  final List<DiscussionReply> replies;

  const DiscussionPost({
    required this.id,
    required this.authorName,
    required this.authorRoleLabel,
    required this.title,
    required this.message,
    required this.createdAtLabel,
    this.replies = const [],
  });

  DiscussionPost copyWith({
    String? id,
    String? authorName,
    String? authorRoleLabel,
    String? title,
    String? message,
    String? createdAtLabel,
    List<DiscussionReply>? replies,
  }) {
    return DiscussionPost(
      id: id ?? this.id,
      authorName: authorName ?? this.authorName,
      authorRoleLabel: authorRoleLabel ?? this.authorRoleLabel,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAtLabel: createdAtLabel ?? this.createdAtLabel,
      replies: replies ?? this.replies,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorName': authorName,
      'authorRoleLabel': authorRoleLabel,
      'title': title,
      'message': message,
      'createdAtLabel': createdAtLabel,
      'replies': replies.map((r) => r.toMap()).toList(),
    };
  }

  factory DiscussionPost.fromMap(
    Map<String, dynamic> map, {
    String? fallbackId,
  }) {
    final rawReplies = map['replies'] as List<dynamic>? ?? const [];
    final parsedReplies = rawReplies
        .where((item) => item is Map)
        .map(
          (item) =>
              DiscussionReply.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();

    return DiscussionPost(
      id: (map['id'] ?? fallbackId ?? '').toString(),
      authorName: (map['authorName'] ?? '').toString(),
      authorRoleLabel: (map['authorRoleLabel'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      message: (map['message'] ?? '').toString(),
      createdAtLabel: (map['createdAtLabel'] ?? '').toString(),
      replies: parsedReplies,
    );
  }
}
