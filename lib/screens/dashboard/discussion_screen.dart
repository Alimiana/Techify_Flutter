import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/curriculum_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

class _ThreadReply {
  final String author;
  final String role;
  final String timeLabel;
  final String content;

  const _ThreadReply({
    required this.author,
    required this.role,
    required this.timeLabel,
    required this.content,
  });
}

class _DiscussionTopicItem {
  final String id;
  final String courseTitle;
  final String chapterTag;
  final String authorName;
  final String authorInitials;
  final String timeLabel;
  final String title;
  final String content;
  final List<_ThreadReply> replies;

  _DiscussionTopicItem({
    required this.id,
    required this.courseTitle,
    required this.chapterTag,
    required this.authorName,
    required this.authorInitials,
    required this.timeLabel,
    required this.title,
    required this.content,
    required this.replies,
  });
}

class DiscussionScreen extends StatefulWidget {
  final TechfiyController controller;

  const DiscussionScreen({super.key, required this.controller});

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen> {
  bool _isCreatingTopic = false;
  String _selectedCourseFilter = 'Semua';

  // Form Topik Baru
  late CurriculumCourse _selectedCourseForNew;
  final TextEditingController _chapterController = TextEditingController(
    text: 'Bab 1 · Konsep Dasar',
  );
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  final List<_DiscussionTopicItem> _topics = [
    _DiscussionTopicItem(
      id: 'd1',
      courseTitle: 'Pemrograman Berorientasi Objek',
      chapterTag: 'Bab 3 · Enkapsulasi',
      authorName: 'Rafi Pratama',
      authorInitials: 'RP',
      timeLabel: '2 jam lalu',
      title: 'Kapan sebaiknya memakai protected dibanding private?',
      content: 'Halo teman-teman dan Pak Andi, saat membuat hierarki class Mahasiswa dan AsistenDosen, apakah atribut nim lebih baik tetap private dengan getter atau protected?',
      replies: [
        const _ThreadReply(
          author: 'Dr. Andi Saputra',
          role: 'Dosen',
          timeLabel: '1 jam lalu',
          content: 'Gunakan private sebagai standar utama agar validasi setter tetap terpusat di superclass. Gunakan protected hanya jika subclass membutuhkan akses langsung yang terkontrol.',
        ),
      ],
    ),
    _DiscussionTopicItem(
      id: 'd2',
      courseTitle: 'Basis Data',
      chapterTag: 'Bab 3 · Normalisasi Data',
      authorName: 'Nadia Maharani',
      authorInitials: 'NM',
      timeLabel: 'Kemarin',
      title: 'Perbedaan praktis 3NF dan BCNF pada tabel KRS',
      content: 'Pada studi kasus tabel KRS yang memiliki dua candidate key, bagaimana cara cepat mengecek apakah skema sudah memenuhi BCNF?',
      replies: const [],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCourseForNew = CurriculumRepository.courses.first;
  }

  @override
  void dispose() {
    _chapterController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _openNewTopicPage() {
    setState(() {
      _isCreatingTopic = true;
      _selectedCourseForNew = CurriculumRepository.courses.first;
      _chapterController.text = 'Bab 1 · Konsep Dasar';
      _titleController.clear();
      _bodyController.clear();
    });
  }

  void _publishTopic() {
    final isEn = widget.controller.isEnglish;
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    final chapter = _chapterController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            isEn
                ? 'Please enter both discussion title and content.'
                : 'Judul diskusi dan isi diskusi wajib diisi.',
            style: GoogleFonts.dmSans(fontWeight: FontWeight.w500),
          ),
        ),
      );
      return;
    }

    final userName = widget.controller.currentUser?.name ?? 'Alimiana';
    final initials = userName.trim().isNotEmpty
        ? userName
              .trim()
              .substring(0, userName.trim().length >= 2 ? 2 : 1)
              .toUpperCase()
        : 'AL';

    setState(() {
      _topics.insert(
        0,
        _DiscussionTopicItem(
          id: 'd_${DateTime.now().millisecondsSinceEpoch}',
          courseTitle: _selectedCourseForNew.titleId,
          chapterTag: chapter.isEmpty ? 'Bab 1 · Konsep Dasar' : chapter,
          authorName: userName,
          authorInitials: initials,
          timeLabel: isEn ? 'Just now' : 'Baru saja',
          title: title,
          content: body,
          replies: [],
        ),
      );
      _isCreatingTopic = false;
    });

    widget.controller.addXp(
      15,
      titleId: 'Menerbitkan topik diskusi: $title',
      titleEn: 'Published discussion topic: $title',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        content: Text(
          isEn
              ? 'Discussion topic published! (+15 XP)'
              : 'Topik diskusi berhasil diterbitkan! (+15 XP)',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _openReplySheet(_DiscussionTopicItem topic) {
    final isEn = widget.controller.isEnglish;
    final replyCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          isEn ? 'Reply to Discussion' : 'Balas Diskusi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: TextField(
            controller: replyCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: isEn
                  ? 'Write your answer or comment...'
                  : 'Tulis tanggapan atau jawaban Anda...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isEn ? 'Cancel' : 'Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = replyCtrl.text.trim();
              if (text.isEmpty) return;
              final userName =
                  widget.controller.currentUser?.name ?? 'Alimiana';
              setState(() {
                topic.replies.add(
                  _ThreadReply(
                    author: userName,
                    role: 'Mahasiswa',
                    timeLabel: isEn ? 'Just now' : 'Baru saja',
                    content: text,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(isEn ? 'Send Reply' : 'Kirim Balasan'),
          ),
        ],
      ),
    ).whenComplete(replyCtrl.dispose);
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
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 28,
          isMobile ? 16 : 24,
          isMobile ? 16 : 28,
          36,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _isCreatingTopic ? 760 : 920),
            child: _isCreatingTopic
                ? _buildNewTopicForm(
                    isEn: isEn,
                    isDark: isDark,
                    isMobile: isMobile,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    titleColor: titleColor,
                  )
                : _buildDiscussionFeed(
                    isEn: isEn,
                    isDark: isDark,
                    isMobile: isMobile,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    titleColor: titleColor,
                    subColor: subColor,
                  ),
          ),
        ),
      ),
    );
  }

  // Halaman Topik Baru (Sesuai Tangkapan Layar)
  Widget _buildNewTopicForm({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
  }) {
    final courses = CurriculumRepository.courses;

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
                onTap: () => setState(() => _isCreatingTopic = false),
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
            Text(
              isEn ? 'New Topic' : 'Topik Baru',
              style: GoogleFonts.plusJakartaSans(
                fontSize: isMobile ? 20 : 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: titleColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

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
              // 1. Mata Kuliah
              Text(
                isEn ? 'Course' : 'Mata Kuliah',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<CurriculumCourse>(
                value: _selectedCourseForNew,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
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
                items: courses.map((course) {
                  return DropdownMenuItem<CurriculumCourse>(
                    value: course,
                    child: Text(
                      isEn ? course.titleEn : course.titleId,
                      style: GoogleFonts.dmSans(
                        fontSize: 13.5,
                        color: titleColor,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() {
                    _selectedCourseForNew = val;
                    if (val.chapters.isNotEmpty) {
                      _chapterController.text = isEn
                          ? val.chapters.first.titleEn
                          : val.chapters.first.titleId;
                    }
                  });
                },
              ),

              const SizedBox(height: 16),

              // 2. Topik / Bab
              Text(
                isEn ? 'Topic / Chapter' : 'Topik / Bab',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _chapterController,
                style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                decoration: InputDecoration(
                  hintText: 'Bab 1 · Konsep Dasar',
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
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

              const SizedBox(height: 16),

              // 3. Judul Diskusi
              Text(
                isEn ? 'Discussion Title' : 'Judul Diskusi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                decoration: InputDecoration(
                  hintText: isEn
                      ? 'Write a clear question or discussion title'
                      : 'Tulis pertanyaan atau topik diskusi yang jelas',
                  hintStyle: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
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

              const SizedBox(height: 16),

              // 4. Isi Diskusi
              Text(
                isEn ? 'Discussion Content' : 'Isi Diskusi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _bodyController,
                minLines: 4,
                maxLines: 6,
                style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                decoration: InputDecoration(
                  hintText: isEn
                      ? 'Explain the context, challenge, or your thoughts...'
                      : 'Jelaskan konteks, kendala, atau pendapat Anda...',
                  hintStyle: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : Colors.white,
                  contentPadding: const EdgeInsets.all(14),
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

              const SizedBox(height: 20),

              // Tombol Penuh: Terbitkan Topik
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _publishTopic,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEn ? 'Publish Topic' : 'Terbitkan Topik',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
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

  // Halaman Daftar Diskusi
  Widget _buildDiscussionFeed({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final courseNames = [
      'Semua',
      ...CurriculumRepository.courses.map((c) => c.titleId),
    ];

    final filteredTopics = _selectedCourseFilter == 'Semua'
        ? _topics
        : _topics.where((t) => t.courseTitle == _selectedCourseFilter).toList();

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
                    isEn ? 'Discussion' : 'Diskusi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 20 : 23,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn ? 'Academic Q&A forum with classmates and lecturers' : 'Forum tanya jawab dan diskusi mata kuliah bersama dosen',
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: _openNewTopicPage,
              icon: const Icon(Icons.add_rounded, size: 18),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              label: Text(
                isEn ? 'New Topic' : 'Topik Baru',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: courseNames.map((name) {
              final isSelected = _selectedCourseFilter == name;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: surfaceColor,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : borderColor,
                  ),
                  labelStyle: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : subColor,
                  ),
                  label: Text(name),
                  onSelected: (_) =>
                      setState(() => _selectedCourseFilter = name),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 18),

        ...filteredTopics.map((topic) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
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
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${topic.courseTitle} · ${topic.chapterTag}',
                        style: GoogleFonts.dmSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      topic.timeLabel,
                      style: GoogleFonts.dmSans(
                        fontSize: 11.5,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  topic.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  topic.content,
                  style: GoogleFonts.dmSans(
                    fontSize: 13.5,
                    height: 1.5,
                    color: subColor,
                  ),
                ),
                if (topic.replies.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ...topic.replies.map(
                    (rep) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceElevated
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                rep.author,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '· ${rep.role} · ${rep.timeLabel}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11.5,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            rep.content,
                            style: GoogleFonts.dmSans(
                              fontSize: 12.5,
                              height: 1.45,
                              color: subColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Divider(height: 1, color: borderColor),
                const SizedBox(height: 10),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        topic.authorInitials,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      topic.authorName,
                      style: GoogleFonts.dmSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _openReplySheet(topic),
                      icon: const Icon(Icons.reply_rounded, size: 16),
                      label: Text(
                        isEn
                            ? 'Reply (${topic.replies.length})'
                            : 'Balas (${topic.replies.length})',
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
