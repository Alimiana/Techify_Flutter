import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

typedef ModerationJsonMap = Map<String, dynamic>;
typedef ModerationQuerySnapshot = QuerySnapshot<ModerationJsonMap>;

// =============================================================================
// HALAMAN 1: BUAT & EDIT PENGUMUMAN AKADEMIK
// =============================================================================
class AdminAnnouncementFormPage extends StatefulWidget {
  final TechfiyController controller;
  final FirebaseFirestore db;
  final String? docId;
  final ModerationJsonMap? existingData;

  const AdminAnnouncementFormPage({
    super.key,
    required this.controller,
    required this.db,
    this.docId,
    this.existingData,
  });

  @override
  State<AdminAnnouncementFormPage> createState() =>
      _AdminAnnouncementFormPageState();
}

class _AdminAnnouncementFormPageState
    extends State<AdminAnnouncementFormPage> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late String _targetRole;
  bool _isSending = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(
      text: widget.existingData?['title']?.toString() ?? '',
    );
    _bodyCtrl = TextEditingController(
      text: widget.existingData?['body']?.toString() ?? '',
    );
    final rawTarget = (widget.existingData?['targetRole'] ?? 'all').toString();
    _targetRole = ['all', 'mahasiswa', 'dosen'].contains(rawTarget)
        ? rawTarget
        : 'all';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final isEn = widget.controller.isEnglish;
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();

    if (title.isEmpty || body.isEmpty) {
      setState(() {
        _errorMsg = isEn
            ? 'Announcement title and message are required.'
            : 'Judul dan isi pengumuman wajib diisi.';
      });
      return;
    }

    setState(() {
      _isSending = true;
      _errorMsg = null;
    });

    try {
      if (widget.docId == null) {
        await widget.db.collection('announcements').add({
          'title': title,
          'body': body,
          'targetRole': _targetRole,
          'authorName': widget.controller.currentUser?.name ?? 'Admin Prodi',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await widget.db.collection('announcements').doc(widget.docId).update({
          'title': title,
          'body': body,
          'targetRole': _targetRole,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            widget.docId == null
                ? widget.controller.t(
                    'Pengumuman akademik berhasil dipublikasikan!',
                    'Academic announcement published!',
                  )
                : widget.controller.t(
                    'Pengumuman akademik berhasil diperbarui!',
                    'Academic announcement updated!',
                  ),
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _errorMsg = 'Gagal menyimpan pengumuman: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);
    final fillBg = isDark
        ? AppColors.darkSurfaceElevated
        : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
        title: Text(
          widget.docId == null
              ? (isEn
                    ? 'Broadcast Academic Announcement'
                    : 'Buat Pengumuman Akademik')
              : (isEn ? 'Edit Announcement' : 'Edit Pengumuman Akademik'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMsg != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        _errorMsg!,
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Text(
                    isEn ? 'Target Audience' : 'Target Penerima',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _targetRole,
                    dropdownColor: isDark
                        ? AppColors.darkSurfaceElevated
                        : Colors.white,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(
                          isEn
                              ? 'All Users (Students & Lecturers)'
                              : 'Semua Pengguna (Mahasiswa & Dosen)',
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'mahasiswa',
                        child: Text(
                          isEn ? 'Students Only' : 'Khusus Mahasiswa',
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'dosen',
                        child: Text(
                          isEn ? 'Lecturers Only' : 'Khusus Dosen',
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _targetRole = v);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Announcement Title' : 'Judul Pengumuman',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleCtrl,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      hintText: isEn
                          ? 'e.g., Midterm Exam Schedule'
                          : 'Misal: Jadwal UTS Semester Ganjil',
                      hintStyle: GoogleFonts.dmSans(
                        fontSize: 13.5,
                        color: subColor,
                      ),
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Message Details' : 'Isi Pengumuman',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _bodyCtrl,
                    minLines: 4,
                    maxLines: 8,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      hintText: isEn
                          ? 'Write full announcement details here...'
                          : 'Tulis detail informasi akademik secara lengkap...',
                      hintStyle: GoogleFonts.dmSans(
                        fontSize: 13.5,
                        color: subColor,
                      ),
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSending ? null : _publish,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      label: Text(
                        _isSending
                            ? (isEn ? 'Saving...' : 'Menyimpan...')
                            : (widget.docId == null
                                  ? (isEn
                                        ? 'Publish Announcement'
                                        : 'Publikasikan Pengumuman')
                                  : (isEn
                                        ? 'Update Announcement'
                                        : 'Simpan Perubahan')),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// HALAMAN 2: DETAIL & MODERASI TOPIK DISKUSI
// =============================================================================
class AdminDiscussionDetailPage extends StatelessWidget {
  final TechfiyController controller;
  final FirebaseFirestore db;
  final String docId;
  final ModerationJsonMap data;

  const AdminDiscussionDetailPage({
    super.key,
    required this.controller,
    required this.db,
    required this.docId,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final isEn = controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    final title = (data['title'] ?? 'Topik Diskusi').toString();
    final courseTag = (data['courseTag'] ?? 'Umum').toString();
    final author = (data['authorName'] ?? 'Pengguna').toString();
    final authorRole = (data['authorRole'] ?? '').toString();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
        title: Text(
          isEn ? 'Thread Moderation' : 'Detail Moderasi Diskusi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        actions: [
          IconButton(
            tooltip: isEn ? 'Delete Thread' : 'Hapus Topik Diskusi',
            onPressed: () async {
              await db.collection('discussions').doc(docId).delete();
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            courseTag,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Dibuat oleh: $author ${authorRole.isNotEmpty ? "($authorRole)" : ""}',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isEn ? 'Replies in Thread' : 'Balasan dalam Diskusi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  StreamBuilder<ModerationQuerySnapshot>(
                    stream: db
                        .collection('discussions')
                        .doc(docId)
                        .collection('messages')
                        .snapshots(),
                    builder: (context, msgSnap) {
                      final msgs = msgSnap.data?.docs ?? [];
                      if (msgs.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor),
                          ),
                          child: Text(
                            isEn
                                ? 'No replies in this thread yet.'
                                : 'Belum ada balasan pesan di topik ini.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: subColor,
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: msgs.map((mDoc) {
                          final m = mDoc.data();
                          final sender = (m['senderName'] ??
                                  m['authorName'] ??
                                  'Pengguna')
                              .toString();
                          final text = (m['text'] ?? m['content'] ?? '')
                              .toString();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sender,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: titleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        text,
                                        style: GoogleFonts.dmSans(
                                          fontSize: 13,
                                          height: 1.45,
                                          color: subColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip:
                                      isEn ? 'Delete Reply' : 'Hapus Balasan',
                                  onPressed: () => db
                                      .collection('discussions')
                                      .doc(docId)
                                      .collection('messages')
                                      .doc(mDoc.id)
                                      .delete(),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                    color: Colors.red.shade400,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}