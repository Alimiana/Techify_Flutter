import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/curriculum_data.dart';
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

class DiscussionTopicRepository {
  static String? pendingTopicId;
  static final Map<String, String> _titleToIdIndex = {};

  static void indexTopic(String title, String id) {
    _titleToIdIndex[title.trim().toLowerCase()] = id;
  }

  static void openFromHistoryTitle(String rawHistoryTitle) {
    final cleaned = rawHistoryTitle
        .replaceFirst(
          RegExp(r'^(Diskusi|Discussion)\s*[-·]\s*', caseSensitive: false),
          '',
        )
        .trim()
        .toLowerCase();
    pendingTopicId = _titleToIdIndex[cleaned];
  }
}

class _CloudChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderInitials;
  final String roleLabel;
  final Color avatarColor;
  final DateTime createdAt;
  final String text;
  final String? replyToAuthor;
  final String? replyToPreview;
  final Map<String, List<String>> reactions;

  _CloudChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderInitials,
    required this.roleLabel,
    required this.avatarColor,
    required this.createdAt,
    required this.text,
    this.replyToAuthor,
    this.replyToPreview,
    required this.reactions,
  });

  factory _CloudChatMessage.fromDoc(QueryDocumentSnapshot doc) {
    final data = _docMap(doc);
    final rawTs = data['createdAt'];
    final dt = rawTs is Timestamp ? rawTs.toDate() : DateTime.now();

    final rawReactions = data['reactions'];
    final parsedReactions = <String, List<String>>{};
    if (rawReactions is Map) {
      rawReactions.forEach((key, value) {
        if (value is List) {
          parsedReactions[key.toString()] = value
              .map((e) => e.toString())
              .toList();
        }
      });
    }

    final colorVal = data['avatarColorValue'];
    return _CloudChatMessage(
      id: doc.id,
      senderId: (data['senderId'] ?? '').toString(),
      senderName: (data['senderName'] ?? 'Pengguna').toString(),
      senderInitials: (data['senderInitials'] ?? 'PG').toString(),
      roleLabel: (data['roleLabel'] ?? 'Mahasiswa').toString(),
      avatarColor: colorVal is int ? Color(colorVal) : AppColors.primary,
      createdAt: dt,
      text: (data['text'] ?? '').toString(),
      replyToAuthor: data['replyToAuthor']?.toString(),
      replyToPreview: data['replyToPreview']?.toString(),
      reactions: parsedReactions,
    );
  }
}

class _CloudTopic {
  final String id;
  final String courseTag;
  final String title;
  final String authorName;
  final String authorRole;
  final String lastMessagePreview;
  final int messageCount;
  final DateTime updatedAt;

  _CloudTopic({
    required this.id,
    required this.courseTag,
    required this.title,
    required this.authorName,
    required this.authorRole,
    required this.lastMessagePreview,
    required this.messageCount,
    required this.updatedAt,
  });

  String get slug => title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
      .trim()
      .replaceAll(RegExp(r'\s+'), '-');

  factory _CloudTopic.fromDoc(DocumentSnapshot doc) {
    final data = _docMap(doc);
    final rawTs = data['updatedAt'];
    final dt = rawTs is Timestamp ? rawTs.toDate() : DateTime.now();

    return _CloudTopic(
      id: doc.id,
      courseTag: (data['courseTag'] ?? 'Umum').toString(),
      title: (data['title'] ?? 'Topik Diskusi').toString(),
      authorName: (data['authorName'] ?? 'Mahasiswa').toString(),
      authorRole: (data['authorRole'] ?? 'Mahasiswa').toString(),
      lastMessagePreview: (data['lastMessagePreview'] ?? '').toString(),
      messageCount: (data['messageCount'] is int)
          ? data['messageCount'] as int
          : 1,
      updatedAt: dt,
    );
  }
}

class DiscussionScreen extends StatefulWidget {
  final TechfiyController controller;
  final String? initialTopicId;

  const DiscussionScreen({
    super.key,
    required this.controller,
    this.initialTopicId,
  });

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _selectedCourseFilter = 'Semua';
  String? _activeTopicId;
  _CloudChatMessage? _replyingTo;
  bool _showMemberSidebar = true;
  bool _isSending = false;

  final TextEditingController _chatInputController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _activeTopicId =
        widget.initialTopicId ?? DiscussionTopicRepository.pendingTopicId;
    DiscussionTopicRepository.pendingTopicId = null;
  }

  @override
  void dispose() {
    _chatInputController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  String get _currentUserId =>
      widget.controller.currentUser?.email ??
      widget.controller.currentUser?.name ??
      'guest_user';

  String get _currentUserName =>
      widget.controller.currentUser?.name ?? 'Alimiana';

  String get _currentUserRole =>
      widget.controller.currentUser?.role.name == 'dosen'
      ? 'Dosen'
      : 'Mahasiswa';

  String get _currentUserInitials {
    final trimmed = _currentUserName.trim();
    if (trimmed.length >= 2) return trimmed.substring(0, 2).toUpperCase();
    return 'AL';
  }

  int get _currentAvatarColorValue =>
      _currentUserRole == 'Dosen' ? 0xFF0F766E : 0xFF0284C7;

  void _openTopicChat(String topicId) {
    setState(() {
      _activeTopicId = topicId;
      _replyingTo = null;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent + 180,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatRelativeTime(DateTime dt, bool isEn) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return isEn ? 'Just now' : 'Baru saja';
    if (diff.inMinutes < 60) {
      return isEn ? '${diff.inMinutes}m ago' : '${diff.inMinutes} mnt lalu';
    }
    if (diff.inHours < 24) {
      return isEn ? '${diff.inHours}h ago' : '${diff.inHours} jam lalu';
    }
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
  }

  String _formatMessageTimestamp(DateTime dt, bool isEn) {
    final now = DateTime.now();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    if (isToday) {
      return isEn ? 'Today at $hh:$mm' : 'Hari ini pukul $hh:$mm';
    }
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} $hh:$mm';
  }

  Future<void> _sendChatMessage(String topicId) async {
    final text = _chatInputController.text.trim();
    if (text.isEmpty || _isSending) return;

    final replyAuthor = _replyingTo?.senderName;
    final replyPreview = _replyingTo?.text;

    setState(() {
      _isSending = true;
      _chatInputController.clear();
      _replyingTo = null;
    });

    try {
      final topicRef = _firestore.collection('discussions').doc(topicId);
      await topicRef.collection('messages').add({
        'senderId': _currentUserId,
        'senderName': _currentUserName,
        'senderInitials': _currentUserInitials,
        'roleLabel': _currentUserRole,
        'avatarColorValue': _currentAvatarColorValue,
        'text': text,
        'replyToAuthor': replyAuthor,
        'replyToPreview': replyPreview,
        'reactions': {},
        'createdAt': FieldValue.serverTimestamp(),
      });

      await topicRef.update({
        'lastMessagePreview': '$_currentUserName: $text',
        'messageCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Gagal mengirim pesan: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _toggleReaction(
    String topicId,
    _CloudChatMessage msg,
    String emoji,
  ) async {
    final msgRef = _firestore
        .collection('discussions')
        .doc(topicId)
        .collection('messages')
        .doc(msg.id);

    final reactedUsers = msg.reactions[emoji] ?? [];
    final alreadyReacted = reactedUsers.contains(_currentUserId);

    try {
      await msgRef.update({
        'reactions.$emoji': alreadyReacted
            ? FieldValue.arrayRemove([_currentUserId])
            : FieldValue.arrayUnion([_currentUserId]),
      });
    } catch (_) {}
  }

  List<String> _buildCourseOptions(
    bool isEn,
    List<QueryDocumentSnapshot> cloudCourseDocs,
  ) {
    final generalLabel = isEn ? 'General' : 'Umum';
    final seenLower = <String>{};
    final items = <String>[];

    void addUnique(String raw) {
      final clean = raw.trim();
      if (clean.isEmpty) return;
      final key = clean.toLowerCase();
      if (seenLower.add(key)) {
        items.add(clean);
      }
    }

    for (final c in CurriculumRepository.courses) {
      addUnique(isEn ? c.titleEn : c.titleId);
    }
    for (final doc in cloudCourseDocs) {
      final d = _docMap(doc);
      addUnique((d['title'] ?? '').toString());
    }
    addUnique(generalLabel);
    return items;
  }

  Future<void> _openCreateTopicModal(List<String> courseOptions) async {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleCtrl = TextEditingController();
    final firstMsgCtrl = TextEditingController();

    String selectedCourse = courseOptions.contains(_selectedCourseFilter)
        ? _selectedCourseFilter
        : courseOptions.first;
    bool isSubmitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final titleColor = isDark
                ? AppColors.darkTextPrimary
                : const Color(0xFF0F172A);
            final subColor = isDark
                ? AppColors.darkTextSecondary
                : const Color(0xFF64748B);
            final borderColor = isDark
                ? AppColors.darkBorder
                : const Color(0xFFE2E8F0);

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        isEn
                            ? 'Create New Discussion Topic'
                            : 'Buat Topik Diskusi Baru',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: Icon(Icons.close_rounded, color: subColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isEn ? 'Course / Subject' : 'Mata Kuliah',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCourse,
                    dropdownColor: isDark
                        ? AppColors.darkSurfaceElevated
                        : Colors.white,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                    items: courseOptions
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedCourse = val);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isEn ? 'Topic Title' : 'Judul Topik',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleCtrl,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      hintText: isEn
                          ? 'e.g., Polymorphism & Overriding in Java'
                          : 'Contoh: Polymorphism & Overriding di Java',
                      hintStyle: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: subColor,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isEn ? 'Opening Message' : 'Pesan Pembuka Chat',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: firstMsgCtrl,
                    minLines: 3,
                    maxLines: 5,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      hintText: isEn
                          ? 'Write your question or message for lecturers & classmates...'
                          : 'Tulis pertanyaan atau pesan untuk ditanggapi dosen & mahasiswa lain...',
                      hintStyle: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: subColor,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final topicTitle = titleCtrl.text.trim();
                              final openingText = firstMsgCtrl.text.trim();
                              if (topicTitle.isEmpty || openingText.isEmpty) {
                                return;
                              }

                              setModalState(() => isSubmitting = true);

                              try {
                                final topicDoc = await _firestore
                                    .collection('discussions')
                                    .add({
                                      'courseTag': selectedCourse,
                                      'title': topicTitle,
                                      'authorId': _currentUserId,
                                      'authorName': _currentUserName,
                                      'authorRole': _currentUserRole,
                                      'lastMessagePreview':
                                          '$_currentUserName: $openingText',
                                      'messageCount': 1,
                                      'createdAt': FieldValue.serverTimestamp(),
                                      'updatedAt': FieldValue.serverTimestamp(),
                                    });

                                await topicDoc.collection('messages').add({
                                  'senderId': _currentUserId,
                                  'senderName': _currentUserName,
                                  'senderInitials': _currentUserInitials,
                                  'roleLabel': _currentUserRole,
                                  'avatarColorValue': _currentAvatarColorValue,
                                  'text': openingText,
                                  'replyToAuthor': null,
                                  'replyToPreview': null,
                                  'reactions': {},
                                  'createdAt': FieldValue.serverTimestamp(),
                                });

                                DiscussionTopicRepository.indexTopic(
                                  topicTitle,
                                  topicDoc.id,
                                );

                                widget.controller.addXp(
                                  20,
                                  titleId: 'Diskusi - $topicTitle',
                                  titleEn: 'Discussion - $topicTitle',
                                );

                                if (ctx.mounted) Navigator.pop(ctx);
                                _openTopicChat(topicDoc.id);
                              } catch (e) {
                                setModalState(() => isSubmitting = false);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      content: Text(
                                        'Gagal membuat topik di Cloud: $e',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.forum_rounded, size: 17),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      label: Text(
                        isSubmitting
                            ? (isEn ? 'Creating...' : 'Menyimpan...')
                            : (isEn
                                  ? 'Create Topic & Open Chat (+20 XP)'
                                  : 'Buat Topik & Masuk Chat (+20 XP)'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 760;

    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('courses').snapshots(),
      builder: (context, coursesSnap) {
        final cloudCourses = coursesSnap.data?.docs ?? [];
        final courseOptions = _buildCourseOptions(isEn, cloudCourses);

        return StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('discussions')
              .orderBy('updatedAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            final allTopics = docs.map(_CloudTopic.fromDoc).toList();
            for (final t in allTopics) {
              DiscussionTopicRepository.indexTopic(t.title, t.id);
            }

            // 1. Jika sedang di dalam topik, buka ruang chat real-time
            if (_activeTopicId != null) {
              final activeMatches = allTopics.where(
                (t) => t.id == _activeTopicId,
              );
              if (activeMatches.isNotEmpty) {
                return _buildProfessionalDiscordRoom(
                  activeTopic: activeMatches.first,
                  allTopics: allTopics,
                  courseOptions: courseOptions,
                  isEn: isEn,
                  isDark: isDark,
                  isMobile: isMobile,
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const TechfiyListSkeleton(itemCount: 4);
              }
            }

            // 2. Halaman Utama Daftar Topik Cloud + Tombol Plus (+) Melayang di Kanan Bawah
            final allLabel = isEn ? 'All' : 'Semua';
            final filters = [allLabel, ...courseOptions];
            final isAllSelected =
                _selectedCourseFilter == 'Semua' ||
                _selectedCourseFilter == 'All';
            final displayedTopics = isAllSelected
                ? allTopics
                : allTopics.where((t) {
                    if (t.courseTag == _selectedCourseFilter) return true;
                    for (final c in CurriculumRepository.courses) {
                      if ((_selectedCourseFilter == c.titleId ||
                              _selectedCourseFilter == c.titleEn) &&
                          (t.courseTag == c.titleId ||
                              t.courseTag == c.titleEn)) {
                        return true;
                      }
                    }
                    if ((_selectedCourseFilter == 'Umum' ||
                            _selectedCourseFilter == 'General') &&
                        (t.courseTag == 'Umum' || t.courseTag == 'General')) {
                      return true;
                    }
                    return false;
                  }).toList();

            return Container(
              color: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        isMobile ? 16 : 28,
                        isMobile ? 16 : 24,
                        isMobile ? 16 : 28,
                        92,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isEn
                                              ? 'Class Discussions'
                                              : 'Diskusi Kelas',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: isMobile ? 20 : 23,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.4,
                                            color: titleColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isEn
                                              ? 'Tap the + button on the bottom right to create a live topic'
                                              : 'Tekan tombol + di kanan bawah untuk membuat topik diskusi real-time',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 12.5,
                                            color: subColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.14),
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
                              const SizedBox(height: 16),

                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: filters.map((f) {
                                    final selected =
                                        (f == allLabel && isAllSelected) ||
                                        _selectedCourseFilter == f;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        selected: selected,
                                        selectedColor: AppColors.primary,
                                        backgroundColor: surfaceColor,
                                        side: BorderSide(
                                          color: selected
                                              ? AppColors.primary
                                              : borderColor,
                                        ),
                                        labelStyle: GoogleFonts.dmSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: selected
                                              ? Colors.white
                                              : subColor,
                                        ),
                                        label: Text(f),
                                        onSelected: (_) => setState(
                                          () => _selectedCourseFilter = f,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),

                              const SizedBox(height: 16),

                              if (snapshot.hasError)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.red.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Text(
                                    'Gagal memuat Firestore: ${snapshot.error}',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 13,
                                      color: Colors.red.shade400,
                                    ),
                                  ),
                                )
                              else if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  allTopics.isEmpty)
                                const TechfiyListSkeleton(
                                  itemCount: 3,
                                  padding: EdgeInsets.zero,
                                )
                              else if (displayedTopics.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 36,
                                  ),
                                  decoration: BoxDecoration(
                                    color: surfaceColor,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.forum_outlined,
                                        size: 36,
                                        color: subColor,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        isEn
                                            ? 'No discussion topics yet. Tap + on the bottom right to start!'
                                            : 'Belum ada topik diskusi di Cloud. Tekan tombol + di kanan bawah untuk memulai!',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.dmSans(
                                          fontSize: 13.5,
                                          color: subColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ...displayedTopics.map((topic) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Material(
                                      color: surfaceColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: BorderSide(color: borderColor),
                                      ),
                                      child: InkWell(
                                        onTap: () => _openTopicChat(topic.id),
                                        borderRadius: BorderRadius.circular(16),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 3,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: isDark
                                                          ? AppColors.primary
                                                                .withValues(
                                                                  alpha: 0.18,
                                                                )
                                                          : AppColors.tealBg,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      topic.courseTag,
                                                      style: GoogleFonts.dmSans(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: isDark
                                                            ? AppColors
                                                                  .darkPrimary
                                                            : AppColors.primary,
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Text(
                                                    _formatRelativeTime(
                                                      topic.updatedAt,
                                                      isEn,
                                                    ),
                                                    style: GoogleFonts.dmSans(
                                                      fontSize: 11.5,
                                                      color: subColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                topic.title,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 15.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: titleColor,
                                                    ),
                                              ),
                                              if (topic
                                                  .lastMessagePreview
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 6),
                                                Text(
                                                  topic.lastMessagePreview
                                                      .replaceAll('\n', ' '),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.dmSans(
                                                    fontSize: 12.5,
                                                    color: subColor,
                                                  ),
                                                ),
                                              ],
                                              const SizedBox(height: 10),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .chat_bubble_outline_rounded,
                                                    size: 14,
                                                    color: subColor,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    isEn
                                                        ? '${topic.messageCount} messages'
                                                        : '${topic.messageCount} pesan',
                                                    style: GoogleFonts.dmSans(
                                                      fontSize: 12,
                                                      color: subColor,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Text(
                                                    '· ${topic.authorName}',
                                                    style: GoogleFonts.dmSans(
                                                      fontSize: 12,
                                                      color: subColor,
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Text(
                                                    isEn
                                                        ? 'Open Group Chat'
                                                        : 'Buka Chat Grup',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: isDark
                                                              ? AppColors
                                                                    .darkPrimary
                                                              : AppColors
                                                                    .primary,
                                                        ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    Icons.chevron_right_rounded,
                                                    size: 18,
                                                    color: isDark
                                                        ? AppColors.darkPrimary
                                                        : AppColors.primary,
                                                  ),
                                                ],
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
                    ),
                  ),

                  // Tombol Plus (+) Melayang di Samping Kanan Bawah
                  Positioned(
                    right: isMobile ? 18 : 28,
                    bottom: isMobile ? 18 : 26,
                    child: FloatingActionButton(
                      onPressed: () => _openCreateTopicModal(courseOptions),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      tooltip: isEn ? 'Create New Topic' : 'Buat Topik Baru',
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.add_rounded, size: 28),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================================
  // TAMPILAN RUANG CHAT REAL-TIME
  // =========================================================================
  Widget _buildProfessionalDiscordRoom({
    required _CloudTopic activeTopic,
    required List<_CloudTopic> allTopics,
    required List<String> courseOptions,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
  }) {
    final chatSurface = isDark ? const Color(0xFF111827) : Colors.white;
    final railSurface = isDark
        ? const Color(0xFF0B1120)
        : const Color(0xFFF8FAFC);
    final composerBg = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFF1F5F9);
    final subtleCardBg = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.65)
        : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);
    final textPrimary = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final textBody = isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1E293B);
    final textMuted = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    final isWideDesktop = MediaQuery.of(context).size.width >= 980;

    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('discussions')
          .doc(activeTopic.id)
          .collection('messages')
          .orderBy('createdAt', descending: false)
          .snapshots(),
      builder: (context, msgSnap) {
        final msgDocs = msgSnap.data?.docs ?? [];
        final messages = msgDocs.map(_CloudChatMessage.fromDoc).toList();

        final participants = <String, _CloudChatMessage>{};
        for (final m in messages) {
          participants[m.senderName] = m;
        }

        return Container(
          color: chatSurface,
          child: Row(
            children: [
              // 1. SIDEBAR KIRI CHANNEL TOPIK (Desktop & Tablet)
              if (!isMobile)
                Container(
                  width: 248,
                  decoration: BoxDecoration(
                    color: railSurface,
                    border: Border(right: BorderSide(color: borderColor)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: borderColor),
                          ),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () =>
                                  setState(() => _activeTopicId = null),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isEn ? 'Discussion Threads' : 'Daftar Topik',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  _openCreateTopicModal(courseOptions),
                              tooltip: isEn ? 'New Topic' : 'Buat Topik Baru',
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                                size: 19,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                        child: Text(
                          isEn ? 'CLOUD CHANNELS' : 'CHANNEL TOPIK CLOUD',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: textMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          itemCount: allTopics.length,
                          itemBuilder: (context, idx) {
                            final item = allTopics[idx];
                            final isSelected = item.id == activeTopic.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Material(
                                color: isSelected
                                    ? (isDark
                                          ? AppColors.primary.withValues(
                                              alpha: 0.18,
                                            )
                                          : const Color(0xFFCCFBF1))
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                child: InkWell(
                                  onTap: () => _openTopicChat(item.id),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          '#',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected
                                                ? (isDark
                                                      ? AppColors.darkPrimary
                                                      : AppColors.primary)
                                                : textMuted,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            item.slug,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.dmSans(
                                              fontSize: 13,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? textPrimary
                                                  : textMuted,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

              // 2. AREA UTAMA CHAT REAL-TIME (Tengah)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: chatSurface,
                        border: Border(bottom: BorderSide(color: borderColor)),
                      ),
                      child: Row(
                        children: [
                          if (isMobile) ...[
                            InkWell(
                              onTap: () =>
                                  setState(() => _activeTopicId = null),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 20,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            '#',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              activeTopic.slug,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                          ),
                          if (!isMobile) ...[
                            Container(
                              width: 1,
                              height: 18,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              color: borderColor,
                            ),
                            Expanded(
                              child: Text(
                                '${activeTopic.courseTag} · ${activeTopic.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12.5,
                                  color: textMuted,
                                ),
                              ),
                            ),
                          ] else
                            const Spacer(),
                          if (isWideDesktop)
                            IconButton(
                              onPressed: () => setState(
                                () => _showMemberSidebar = !_showMemberSidebar,
                              ),
                              tooltip: isEn ? 'Participants' : 'Peserta',
                              icon: Icon(
                                Icons.people_outline_rounded,
                                size: 20,
                                color: _showMemberSidebar
                                    ? (isDark
                                          ? AppColors.darkPrimary
                                          : AppColors.primary)
                                    : textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        controller: _chatScrollController,
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.primary.withValues(
                                            alpha: 0.18,
                                          )
                                        : AppColors.tealBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '#',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.darkPrimary
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  activeTopic.title,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: isMobile ? 19 : 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isEn
                                      ? 'Course: ${activeTopic.courseTag} · Started by ${activeTopic.authorName}'
                                      : 'Mata Kuliah: ${activeTopic.courseTag} · Dibuat oleh ${activeTopic.authorName}',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    color: textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: borderColor,
                                    thickness: 1,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    isEn
                                        ? 'Real-time Thread'
                                        : 'Percakapan Real-Time',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: textMuted,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: borderColor,
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (msgSnap.connectionState ==
                                  ConnectionState.waiting &&
                              messages.isEmpty)
                            const TechfiyListSkeleton(
                              itemCount: 2,
                              padding: EdgeInsets.zero,
                            )
                          else
                            ...List.generate(messages.length, (index) {
                              final msg = messages[index];
                              final prevMsg = index > 0
                                  ? messages[index - 1]
                                  : null;
                              final isGroupedWithPrevious =
                                  prevMsg != null &&
                                  prevMsg.senderId == msg.senderId &&
                                  msg.replyToAuthor == null;

                              return _buildDiscordMessageRow(
                                topicId: activeTopic.id,
                                msg: msg,
                                isGrouped: isGroupedWithPrevious,
                                isEn: isEn,
                                isDark: isDark,
                                subtleCardBg: subtleCardBg,
                                borderColor: borderColor,
                                textPrimary: textPrimary,
                                textBody: textBody,
                                textMuted: textMuted,
                              );
                            }),
                        ],
                      ),
                    ),

                    if (_replyingTo != null)
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: railSurface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                          border: Border(
                            top: BorderSide(color: borderColor),
                            left: BorderSide(color: borderColor),
                            right: BorderSide(color: borderColor),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.reply_rounded,
                              size: 15,
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isEn ? 'Replying to ' : 'Membalas ',
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: textMuted,
                              ),
                            ),
                            Text(
                              _replyingTo!.senderName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () => setState(() => _replyingTo = null),
                              child: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        _replyingTo != null ? 0 : 6,
                        16,
                        16,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: composerBg,
                          borderRadius: _replyingTo != null
                              ? const BorderRadius.vertical(
                                  bottom: Radius.circular(12),
                                )
                              : BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                final current = _chatInputController.text;
                                _chatInputController.text =
                                    '${current.isEmpty ? '' : '$current\n'}```java\n// tulis kode di sini\n```';
                              },
                              tooltip: isEn
                                  ? 'Insert code block'
                                  : 'Sisipkan blok kode',
                              icon: Icon(
                                Icons.code_rounded,
                                size: 20,
                                color: textMuted,
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _chatInputController,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) =>
                                    _sendChatMessage(activeTopic.id),
                                style: GoogleFonts.dmSans(
                                  fontSize: 13.5,
                                  color: textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: isEn
                                      ? 'Message #${activeTopic.slug}...'
                                      : 'Kirim pesan ke #${activeTopic.slug}...',
                                  hintStyle: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: textMuted,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _isSending
                                  ? null
                                  : () => _sendChatMessage(activeTopic.id),
                              tooltip: isEn ? 'Send' : 'Kirim',
                              icon: const Icon(
                                Icons.send_rounded,
                                size: 19,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. SIDEBAR KANAN PESERTA TOPIK (Desktop Lebar)
              if (isWideDesktop && _showMemberSidebar)
                Container(
                  width: 224,
                  decoration: BoxDecoration(
                    color: railSurface,
                    border: Border(left: BorderSide(color: borderColor)),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
                    children: [
                      Text(
                        'PESERTA DISKUSI — ${participants.isEmpty ? 1 : participants.length}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (participants.isEmpty)
                        _DiscordMemberTile(
                          name: _currentUserName,
                          initials: _currentUserInitials,
                          statusText: _currentUserRole,
                          avatarColor: Color(_currentAvatarColorValue),
                          nameColor: textPrimary,
                          subColor: textMuted,
                          railSurface: railSurface,
                        )
                      else
                        ...participants.values.map(
                          (p) => _DiscordMemberTile(
                            name: p.senderName,
                            initials: p.senderInitials,
                            statusText: p.roleLabel,
                            avatarColor: p.avatarColor,
                            nameColor: p.roleLabel == 'Dosen'
                                ? (isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.primary)
                                : textPrimary,
                            subColor: textMuted,
                            railSurface: railSurface,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiscordMessageRow({
    required String topicId,
    required _CloudChatMessage msg,
    required bool isGrouped,
    required bool isEn,
    required bool isDark,
    required Color subtleCardBg,
    required Color borderColor,
    required Color textPrimary,
    required Color textBody,
    required Color textMuted,
  }) {
    final isDosen = msg.roleLabel == 'Dosen';
    final hh = msg.createdAt.hour.toString().padLeft(2, '0');
    final mm = msg.createdAt.minute.toString().padLeft(2, '0');
    final timeShort = '$hh:$mm';

    final activeReactions = msg.reactions.entries
        .where((e) => e.value.isNotEmpty)
        .toList();

    return Padding(
      padding: EdgeInsets.only(top: isGrouped ? 3 : 14, bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (msg.replyToAuthor != null)
            Padding(
              padding: const EdgeInsets.only(left: 18, bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 11,
                    margin: const EdgeInsets.only(top: 5, right: 6),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: textMuted, width: 1.6),
                        top: BorderSide(color: textMuted, width: 1.6),
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(6),
                      ),
                    ),
                  ),
                  Text(
                    '@${msg.replyToAuthor}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      msg.replyToPreview ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(fontSize: 11.5, color: textMuted),
                    ),
                  ),
                ],
              ),
            ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isGrouped)
                SizedBox(
                  width: 38,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      timeShort,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: textMuted.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                )
              else
                CircleAvatar(
                  radius: 19,
                  backgroundColor: msg.avatarColor,
                  child: Text(
                    msg.senderInitials,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isGrouped)
                      Row(
                        children: [
                          Text(
                            msg.senderName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isDosen
                                  ? (isDark
                                        ? AppColors.darkPrimary
                                        : AppColors.primary)
                                  : textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: isDosen
                                  ? AppColors.primary
                                  : (isDark
                                        ? const Color(0xFF1E293B)
                                        : const Color(0xFFE2E8F0)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              msg.roleLabel.toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                                color: isDosen ? Colors.white : textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _formatMessageTimestamp(msg.createdAt, isEn),
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: textMuted,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: subtleCardBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () =>
                                      _toggleReaction(topicId, msg, '👍'),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      '👍',
                                      style: TextStyle(fontSize: 11.5),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () =>
                                      setState(() => _replyingTo = msg),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Icon(
                                      Icons.reply_rounded,
                                      size: 14,
                                      color: textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                    if (!isGrouped) const SizedBox(height: 3),

                    _buildFormattedMessageBody(
                      text: msg.text,
                      isEn: isEn,
                      isDark: isDark,
                      textBody: textBody,
                      textMuted: textMuted,
                      borderColor: borderColor,
                    ),

                    if (activeReactions.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: activeReactions.map((entry) {
                          final emoji = entry.key;
                          final users = entry.value;
                          final reactedByMe = users.contains(_currentUserId);
                          return InkWell(
                            onTap: () => _toggleReaction(topicId, msg, emoji),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: reactedByMe
                                    ? AppColors.primary.withValues(alpha: 0.16)
                                    : subtleCardBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: reactedByMe
                                      ? AppColors.primary
                                      : borderColor,
                                ),
                              ),
                              child: Text(
                                '$emoji ${users.length}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormattedMessageBody({
    required String text,
    required bool isEn,
    required bool isDark,
    required Color textBody,
    required Color textMuted,
    required Color borderColor,
  }) {
    final codeRegex = RegExp(r'```(?:[a-zA-Z0-9]+)?\n?([\s\S]*?)```');
    final match = codeRegex.firstMatch(text);

    if (match == null) {
      return Text(
        text,
        style: GoogleFonts.dmSans(
          fontSize: 13.8,
          height: 1.48,
          color: textBody,
        ),
      );
    }

    final beforeCode = text.substring(0, match.start).trim();
    final codeContent = (match.group(1) ?? '').trim();
    final afterCode = text.substring(match.end).trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (beforeCode.isNotEmpty) ...[
          Text(
            beforeCode,
            style: GoogleFonts.dmSans(
              fontSize: 13.8,
              height: 1.48,
              color: textBody,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CODE SNIPPET',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: textMuted,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: codeContent));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 1),
                          content: Text(
                            isEn ? 'Code copied' : 'Kode berhasil disalin',
                          ),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy_rounded, size: 13, color: textMuted),
                        const SizedBox(width: 4),
                        Text(
                          isEn ? 'Copy' : 'Salin',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                codeContent,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12.5,
                  height: 1.45,
                  color: isDark
                      ? const Color(0xFF99F6E4)
                      : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
        if (afterCode.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            afterCode,
            style: GoogleFonts.dmSans(
              fontSize: 13.8,
              height: 1.48,
              color: textBody,
            ),
          ),
        ],
      ],
    );
  }
}

class _DiscordMemberTile extends StatelessWidget {
  final String name;
  final String initials;
  final String statusText;
  final Color avatarColor;
  final Color nameColor;
  final Color subColor;
  final Color railSurface;

  const _DiscordMemberTile({
    required this.name,
    required this.initials,
    required this.statusText,
    required this.avatarColor,
    required this.nameColor,
    required this.subColor,
    required this.railSurface,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: avatarColor,
                child: Text(
                  initials,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(color: railSurface, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: nameColor,
                  ),
                ),
                Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(fontSize: 11, color: subColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}