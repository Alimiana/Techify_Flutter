import 'dart:async';

import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/activity_log.dart';
import '../models/course_module.dart';
import '../models/discussion_item.dart';
import '../models/user_profile.dart';

class TechfiyController extends ChangeNotifier {
  bool isEnglish = false;
  ThemeMode themeMode = ThemeMode.light;
  bool showSplash = true;
  UserProfile? currentUser;

  final List<CourseChapter> chapters = [];
  final List<DiscussionPost> discussions = [];
  final List<ActivityLog> activities = [];

  Timer? _splashTimer;

  TechfiyController() {
    setChapters(InitialTechfiyData.chapters());
    setDiscussions(InitialTechfiyData.discussions());
    setActivities(InitialTechfiyData.activities());
    startSplash();
  }

  void startSplash({Duration duration = const Duration(milliseconds: 1400)}) {
    _splashTimer?.cancel();
    showSplash = true;
    notifyListeners();
    _splashTimer = Timer(duration, () {
      showSplash = false;
      notifyListeners();
    });
  }

  void skipSplash() {
    _splashTimer?.cancel();
    if (showSplash) {
      showSplash = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  String t(String idText, String enText) => isEnglish ? enText : idText;

  void toggleLanguage() {
    isEnglish = !isEnglish;
    notifyListeners();
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void login({
    required AppRole role,
    required String name,
    bool isRegister = false,
  }) {
    final cleanName = name.trim();
    const probe = UserProfile(id: 'probe', name: '', role: AppRole.mahasiswa);
    final resolvedName = cleanName.isEmpty
        ? (role == AppRole.mahasiswa && !isRegister
              ? InitialTechfiyData.defaultUser().name
              : probe.copyWith(role: role).defaultName(isEnglish: isEnglish))
        : cleanName;

    final startingXp =
        (role == AppRole.mahasiswa &&
            resolvedName == InitialTechfiyData.defaultUser().name)
        ? 275
        : (isRegister ? 50 : 120);

    currentUser = UserProfile(
      id: 'user_${role.name}_${DateTime.now().millisecondsSinceEpoch}',
      name: resolvedName,
      role: role,
      xp: startingXp,
    );

    _recordActivity(
      type: ActivityType.profileUpdated,
      titleId: isRegister
          ? 'Mendaftar akun ${currentUser!.roleLabel(isEnglish: false)} ($resolvedName)'
          : 'Masuk sebagai ${currentUser!.roleLabel(isEnglish: false)} ($resolvedName)',
      titleEn: isRegister
          ? 'Registered ${currentUser!.roleLabel(isEnglish: true)} account ($resolvedName)'
          : 'Logged in as ${currentUser!.roleLabel(isEnglish: true)} ($resolvedName)',
    );
    notifyListeners();
  }

  void logout() {
    if (currentUser != null) {
      _recordActivity(
        type: ActivityType.profileUpdated,
        titleId: 'Keluar dari akun ${currentUser!.name}',
        titleEn: 'Logged out from ${currentUser!.name}',
      );
    }
    currentUser = null;
    notifyListeners();
  }

  void addXp(int amount, {required String titleId, required String titleEn}) {
    if (currentUser != null) {
      final nextXp = (currentUser!.xp + amount) < 0
          ? 0
          : currentUser!.xp + amount;
      currentUser = currentUser!.copyWith(xp: nextXp);
    }
    _recordActivity(
      type: ActivityType.lessonCompleted,
      titleId: amount > 0 ? '$titleId (+$amount XP)' : titleId,
      titleEn: amount > 0 ? '$titleEn (+$amount XP)' : titleEn,
    );
    notifyListeners();
  }

  void setChapters(List<CourseChapter> newChapters) {
    chapters
      ..clear()
      ..addAll(newChapters);
    notifyListeners();
  }

  void setDiscussions(List<DiscussionPost> newPosts) {
    discussions
      ..clear()
      ..addAll(newPosts);
    notifyListeners();
  }

  void setActivities(List<ActivityLog> newLogs) {
    activities
      ..clear()
      ..addAll(newLogs);
    notifyListeners();
  }

  void addChapter({
    required String titleId,
    required String titleEn,
    List<LessonTopic>? initialTopics,
  }) {
    final nextNumber = chapters.length + 1;
    final cleanId = titleId.trim().isEmpty
        ? 'Bab $nextNumber Konsep Lanjutan'
        : titleId.trim();
    final cleanEn = titleEn.trim().isEmpty
        ? 'Chapter $nextNumber Advanced Concept'
        : titleEn.trim();

    final topics = (initialTopics != null && initialTopics.isNotEmpty)
        ? initialTopics
        : [
            LessonTopic(
              id: 'topic_${nextNumber}_1',
              titleId: 'Bab $nextNumber - Pengantar Konsep Lanjutan',
              titleEn: 'Chapter $nextNumber - Advanced Concept Intro',
              summaryId: 'Ringkasan konsep inti pada bab ke-$nextNumber.',
              summaryEn: 'Core concept summary for chapter $nextNumber.',
              contentId:
                  'Materi Bab $nextNumber disusun berurutan sebagai kelanjutan dari bab sebelumnya.',
              contentEn:
                  'Chapter $nextNumber material is structured sequentially as a continuation of previous chapters.',
            ),
          ];

    chapters.add(
      CourseChapter(
        id: 'chapter_${nextNumber}_${DateTime.now().millisecondsSinceEpoch}',
        chapterNumber: nextNumber,
        titleId: cleanId,
        titleEn: cleanEn,
        topics: topics,
      ),
    );

    _recordActivity(
      type: ActivityType.chapterAdded,
      titleId: 'Menambahkan Bab $nextNumber: $cleanId',
      titleEn: 'Added Chapter $nextNumber: $cleanEn',
    );
    notifyListeners();
  }

  void toggleTopicCompleted({
    required String chapterId,
    required String topicId,
    int xpReward = 25,
  }) {
    final chapterIndex = chapters.indexWhere((c) => c.id == chapterId);
    if (chapterIndex == -1) return;

    final chapter = chapters[chapterIndex];
    final topicIndex = chapter.topics.indexWhere((t) => t.id == topicId);
    if (topicIndex == -1) return;

    final targetTopic = chapter.topics[topicIndex];
    final nextCompleted = !targetTopic.isCompleted;

    final updatedTopics = List<LessonTopic>.from(chapter.topics);
    updatedTopics[topicIndex] = targetTopic.copyWith(
      isCompleted: nextCompleted,
    );

    chapters[chapterIndex] = chapter.copyWith(topics: updatedTopics);

    if (currentUser != null) {
      final deltaXp = nextCompleted ? xpReward : -xpReward;
      final nextXp = (currentUser!.xp + deltaXp) < 0
          ? 0
          : currentUser!.xp + deltaXp;
      currentUser = currentUser!.copyWith(xp: nextXp);
    }

    _recordActivity(
      type: ActivityType.lessonCompleted,
      titleId: nextCompleted
          ? 'Menyelesaikan topik: ${targetTopic.titleId} (+$xpReward XP)'
          : 'Membatalkan status selesai topik: ${targetTopic.titleId}',
      titleEn: nextCompleted
          ? 'Completed topic: ${targetTopic.titleEn} (+$xpReward XP)'
          : 'Unmarked completed topic: ${targetTopic.titleEn}',
    );
    notifyListeners();
  }

  void addDiscussionPost({required String title, required String message}) {
    final cleanTitle = title.trim();
    final cleanMessage = message.trim();
    if (cleanTitle.isEmpty || cleanMessage.isEmpty) return;

    final authorName =
        currentUser?.name ?? (isEnglish ? 'Guest User' : 'Pengguna Tamu');
    final authorRole = currentUser != null
        ? currentUser!.roleLabel(isEnglish: isEnglish)
        : (isEnglish ? 'Member' : 'Anggota');

    discussions.insert(
      0,
      DiscussionPost(
        id: 'disc_${DateTime.now().millisecondsSinceEpoch}',
        authorName: authorName,
        authorRoleLabel: authorRole,
        title: cleanTitle,
        message: cleanMessage,
        createdAtLabel: _nowLabel(),
      ),
    );

    _recordActivity(
      type: ActivityType.discussionPosted,
      titleId: 'Membuat topik diskusi: $cleanTitle',
      titleEn: 'Created discussion topic: $cleanTitle',
    );
    notifyListeners();
  }

  void addDiscussionReply({required String postId, required String message}) {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) return;

    final index = discussions.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final authorName =
        currentUser?.name ?? (isEnglish ? 'Guest User' : 'Pengguna Tamu');
    final authorRole = currentUser != null
        ? currentUser!.roleLabel(isEnglish: isEnglish)
        : (isEnglish ? 'Member' : 'Anggota');

    final post = discussions[index];
    final nextReplies = List<DiscussionReply>.from(post.replies)
      ..add(
        DiscussionReply(
          id: 'reply_${DateTime.now().millisecondsSinceEpoch}',
          authorName: authorName,
          authorRoleLabel: authorRole,
          message: cleanMessage,
          createdAtLabel: _nowLabel(),
        ),
      );

    discussions[index] = post.copyWith(replies: nextReplies);
    notifyListeners();
  }

  void _recordActivity({
    required ActivityType type,
    required String titleId,
    required String titleEn,
  }) {
    activities.insert(
      0,
      ActivityLog(
        id: 'act_${DateTime.now().millisecondsSinceEpoch}_${activities.length}',
        type: type,
        titleId: titleId,
        titleEn: titleEn,
        timestampLabel: _nowLabel(),
      ),
    );
  }

  String _nowLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return 'Aktivitas Umum • ${now.day}/${now.month} $hh:$mm';
  }
}
