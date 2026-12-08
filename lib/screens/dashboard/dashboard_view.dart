import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/activity_log.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/activity_icon.dart';
import '../../widgets/student_announcements_section.dart';

class DashboardView extends StatelessWidget {
  final TechfiyController controller;
  final VoidCallback onOpenXpModal;
  final void Function(int tabIndex, {bool openSchedule}) onNavigateTab;
  final void Function(String mode) onOpenQuiz;
  final VoidCallback onOpenVideo;
  final VoidCallback onOpenManual;
  final void Function(ActivityLog item) onOpenHistoryItem;
  final VoidCallback onOpenAllHistory;

  const DashboardView({
    super.key,
    required this.controller,
    required this.onOpenXpModal,
    required this.onNavigateTab,
    required this.onOpenQuiz,
    required this.onOpenVideo,
    required this.onOpenManual,
    required this.onOpenHistoryItem,
    required this.onOpenAllHistory,
  });

  @override
  Widget build(BuildContext context) {
    final isEn = controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = controller.currentUser;

    final fullName = user?.name ?? 'Alimiana Rizka Pratama';
    final isMobile = MediaQuery.of(context).size.width < 640;
    final displayName = isMobile ? fullName.split(' ').first : fullName;

    final xp = user?.xp ?? 275;
    final level = (xp ~/ 150) + 1;
    final xpInCurrentLevel = xp % 150;
    final xpRemainingToNext = 150 - xpInCurrentLevel;
    final levelProgressPercent = ((xpInCurrentLevel / 150) * 100).round();

    final menuItems = [
      _DashboardMenuItem(
        id: 'pretest',
        label: 'Pretest',
        subtitle: isEn ? 'Initial Understanding Test' : 'Uji Awal Pemahaman',
        icon: Icons.assignment_turned_in_outlined,
        bgColor: isDark
            ? AppColors.primary.withValues(alpha: 0.18)
            : AppColors.tealBg,
        fgColor: isDark ? AppColors.darkPrimary : AppColors.tealFg,
        onTap: () => onOpenQuiz('pretest'),
      ),
      _DashboardMenuItem(
        id: 'materi',
        label: isEn ? 'Materials' : 'Materi',
        subtitle: isEn ? 'Teaching Modules' : 'Modul Ajar',
        icon: Icons.menu_book_outlined,
        bgColor: isDark
            ? const Color(0xFF0EA5E9).withValues(alpha: 0.16)
            : AppColors.skyBg,
        fgColor: isDark ? const Color(0xFF7DD3FC) : AppColors.skyFg,
        onTap: () => onNavigateTab(2),
      ),
      _DashboardMenuItem(
        id: 'video',
        label: isEn ? 'Study Videos' : 'Video Belajar',
        subtitle: isEn ? 'Watch Visual Materials' : 'Tonton Materi Visual',
        icon: Icons.play_circle_outline_rounded,
        bgColor: isDark
            ? const Color(0xFFF59E0B).withValues(alpha: 0.16)
            : AppColors.amberBg,
        fgColor: isDark ? const Color(0xFFFCD34D) : AppColors.amberFg,
        onTap: onOpenVideo,
      ),
      _DashboardMenuItem(
        id: 'posttest',
        label: 'Posttest',
        subtitle: isEn ? 'Final Understanding Test' : 'Uji Akhir Pemahaman',
        icon: Icons.check_box_outlined,
        bgColor: isDark
            ? const Color(0xFF10B981).withValues(alpha: 0.16)
            : AppColors.emeraldBg,
        fgColor: isDark ? const Color(0xFF6EE7B7) : AppColors.emeraldFg,
        onTap: () => onOpenQuiz('posttest'),
      ),
      _DashboardMenuItem(
        id: 'jadwal',
        label: isEn ? 'Class Schedule' : 'Jadwal Pelajaran',
        subtitle: isEn ? 'Class Timetable' : 'Jadwal Kelas',
        icon: Icons.calendar_today_outlined,
        bgColor: isDark
            ? const Color(0xFF8B5CF6).withValues(alpha: 0.16)
            : AppColors.violetBg,
        fgColor: isDark ? const Color(0xFFC4B5FD) : AppColors.violetFg,
        onTap: () => onNavigateTab(1, openSchedule: true),
      ),
      _DashboardMenuItem(
        id: 'manual',
        label: 'Manual Book',
        subtitle: isEn ? 'User Guide' : 'Panduan Penggunaan',
        icon: Icons.description_outlined,
        bgColor: isDark
            ? const Color(0xFFF43F5E).withValues(alpha: 0.16)
            : AppColors.roseBg,
        fgColor: isDark ? const Color(0xFFFDA4AF) : AppColors.roseFg,
        onTap: onOpenManual,
      ),
    ];

    final parsedHistory = _parseAndGroupActivities(controller.activities, isEn);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Greeting Section
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${isEn ? 'Hello,' : 'Halo,'} $displayName',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 22 : 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn
                        ? 'Welcome back, what would you like to learn today?'
                        : 'Selamat datang, mau belajar apa hari ini?',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (user?.role.name == 'dosen')
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : AppColors.tealBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : const Color(0xFF99F6E4),
                  ),
                ),
                child: Text(
                  isEn ? 'Lecturer Preview Active' : 'Pratinjau Dosen Aktif',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 20),

        // 2. Hero Teal Level & XP Card
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onOpenXpModal,
            borderRadius: BorderRadius.circular(16),
            child: Ink(
              width: double.infinity,
              padding: EdgeInsets.all(isMobile ? 20 : 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0F766E), Color(0xFF147D73)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F766E).withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level $level',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFCCFBF1),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$xp XP',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isMobile ? 26 : 30,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: Colors.white,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.emoji_events_outlined,
                            size: 24,
                            color: Color(0xFFFDE68A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: double.infinity,
                      height: 10,
                      color: Colors.white.withValues(alpha: 0.20),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: (levelProgressPercent / 100).clamp(
                          0.04,
                          1.0,
                        ),
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEn
                            ? '$xpRemainingToNext XP more to level ${level + 1}'
                            : '$xpRemainingToNext XP lagi ke level ${level + 1}',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: const Color(0xFFF0FDFA),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '$levelProgressPercent%',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFF0FDFA),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // 3. 2x3 Interactive Menu Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: menuItems.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: isMobile ? 12 : 16,
            mainAxisSpacing: isMobile ? 12 : 16,
            mainAxisExtent: 124,
          ),
          itemBuilder: (context, index) {
            final item = menuItems[index];
            return Material(
              color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                ),
              ),
              child: InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item.bgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Icon(item.icon, size: 20, color: item.fgColor),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isMobile ? 14 : 15,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // 4. Pengumuman Akademik Real-Time dari Admin
        StudentAnnouncementsSection(controller: controller),

        const SizedBox(height: 20),

        // 5. Riwayat Section (Grouped by Subject)
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.borderLight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        isEn ? 'History' : 'Riwayat',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (controller.activities.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.primary.withValues(alpha: 0.18)
                                : AppColors.bgCanvas,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF99F6E4)
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                          child: Text(
                            '${controller.activities.length}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (controller.activities.isNotEmpty)
                    InkWell(
                      onTap: onOpenAllHistory,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Text(
                          isEn ? 'View All' : 'Lihat Semua',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 14),

              if (controller.activities.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.borderLight,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 24,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isEn
                            ? 'No learning activities recorded today.'
                            : 'Belum ada aktivitas belajar hari ini.',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: parsedHistory.entries.map((entry) {
                    final groupTitle = entry.key;
                    final items = entry.value;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  groupTitle,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : const Color(0xFF334155),
                                  ),
                                ),
                                Text(
                                  isEn
                                      ? '${items.length} activities'
                                      : '${items.length} aktivitas',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : const Color(0xFFF8FAFC)
                                        .withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.borderSubtle,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Column(
                                children: List.generate(items.length, (idx) {
                                  final item = items[idx];
                                  return Column(
                                    children: [
                                      if (idx > 0)
                                        Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: isDark
                                              ? AppColors.darkBorder
                                              : AppColors.borderSubtle,
                                        ),
                                      InkWell(
                                        onTap: () =>
                                            onOpenHistoryItem(item.raw),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              ActivityIcon(type: item.iconType),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    RichText(
                                                      text: TextSpan(
                                                        style: GoogleFonts.dmSans(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: isDark
                                                              ? AppColors
                                                                    .darkTextPrimary
                                                              : AppColors
                                                                    .textPrimary,
                                                        ),
                                                        children: [
                                                          TextSpan(
                                                            text:
                                                                item.typeLabel,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: isDark
                                                                  ? AppColors
                                                                        .darkPrimary
                                                                  : AppColors
                                                                        .primary,
                                                            ),
                                                          ),
                                                          const TextSpan(
                                                            text: ' · ',
                                                            style: TextStyle(
                                                              color: Color(
                                                                0xFF94A3B8,
                                                              ),
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text:
                                                                item.cleanTitle,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      item.subtitleAndTime,
                                                      style: GoogleFonts.dmSans(
                                                        fontSize: 11,
                                                        color: isDark
                                                            ? AppColors
                                                                  .darkTextSecondary
                                                            : AppColors
                                                                  .textMuted,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (item.xp > 0) ...[
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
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
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFF99F6E4,
                                                      ).withValues(alpha: 0.7),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '+${item.xp} XP',
                                                    style:
                                                        GoogleFonts.jetBrainsMono(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: isDark
                                                              ? AppColors
                                                                    .darkPrimary
                                                              : AppColors
                                                                    .primary,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                              ],
                                              const Icon(
                                                Icons.chevron_right_rounded,
                                                size: 18,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Map<String, List<_ParsedHistoryItem>> _parseAndGroupActivities(
    List<ActivityLog> logs,
    bool isEn,
  ) {
    final Map<String, List<_ParsedHistoryItem>> grouped = {};
    final pboGroup = isEn
        ? 'Object-Oriented Programming'
        : 'Pemrograman Berorientasi Objek';
    final generalGroup = isEn ? 'General Activities' : 'Aktivitas Umum';

    for (final log in logs) {
      String rawTitle = isEn ? log.titleEn : log.titleId;
      int xp = 0;

      final xpMatch = RegExp(r'\(\+(\d+)\s*XP\)').firstMatch(rawTitle);
      if (xpMatch != null) {
        xp = int.tryParse(xpMatch.group(1) ?? '0') ?? 0;
        rawTitle = rawTitle.replaceAll(xpMatch.group(0)!, '').trim();
      }

      String iconType = 'materi';
      String typeLabel = isEn ? 'Module' : 'Modul Ajar';
      String cleanTitle = rawTitle;
      bool isCourseSubject = false;

      final lower = rawTitle.toLowerCase();
      if (lower.contains('presensi') || lower.contains('qr')) {
        iconType = 'jadwal';
        typeLabel = isEn ? 'QR Attendance' : 'Presensi QR';
        cleanTitle = rawTitle.replaceFirst(
          RegExp(r'^Presensi QR\s*[-·]\s*', caseSensitive: false),
          '',
        );
        isCourseSubject = true;
      } else if (lower.contains('video')) {
        iconType = 'video';
        typeLabel = isEn ? 'Study Video' : 'Video Belajar';
        cleanTitle = rawTitle.replaceFirst(
          RegExp(r'^Video Belajar\s*[-·]\s*', caseSensitive: false),
          '',
        );
        isCourseSubject = true;
      } else if (lower.contains('modul') ||
          lower.contains('bab') ||
          lower.contains('topik')) {
        iconType = 'materi';
        typeLabel = isEn ? 'Module' : 'Modul Ajar';
        cleanTitle = rawTitle.replaceFirst(
          RegExp(
            r'^(Modul Ajar|Menyelesaikan topik:|Membaca Bab)\s*[-·]?\s*',
            caseSensitive: false,
          ),
          '',
        );
        isCourseSubject = true;
      } else if (lower.contains('pretest')) {
        iconType = 'pretest';
        typeLabel = 'Pretest';
        cleanTitle = rawTitle.replaceFirst(
          RegExp(r'^Pretest\s*[-·]\s*', caseSensitive: false),
          '',
        );
        isCourseSubject = true;
      } else if (lower.contains('posttest')) {
        iconType = 'posttest';
        typeLabel = 'Posttest';
        cleanTitle = rawTitle.replaceFirst(
          RegExp(r'^Posttest\s*[-·]\s*', caseSensitive: false),
          '',
        );
        isCourseSubject = true;
      } else if (lower.contains('manual')) {
        iconType = 'manual';
        typeLabel = 'Manual Book';
        cleanTitle = rawTitle.replaceFirst(
          RegExp(r'^Manual Book\s*[-·]\s*', caseSensitive: false),
          '',
        );
      } else if (lower.contains('jadwal')) {
        iconType = 'jadwal';
        typeLabel = isEn ? 'Class Schedule' : 'Jadwal Pelajaran';
        cleanTitle = rawTitle.replaceFirst(
          RegExp(r'^Jadwal Pelajaran\s*[-·]\s*', caseSensitive: false),
          '',
        );
      } else if (lower.contains('diskusi')) {
        iconType = 'diskusi';
        typeLabel = isEn ? 'Discussion' : 'Diskusi';
      } else {
        iconType = 'checkin';
        typeLabel = isEn ? 'Account' : 'Akun';
      }

      String timePart = log.timestampLabel
          .replaceAll('Aktivitas Umum • ', '')
          .replaceAll('General Activity • ', '');

      final groupKey = isCourseSubject ? pboGroup : generalGroup;
      grouped.putIfAbsent(groupKey, () => []);
      grouped[groupKey]!.add(
        _ParsedHistoryItem(
          raw: log,
          iconType: iconType,
          typeLabel: typeLabel,
          cleanTitle: cleanTitle,
          subtitleAndTime: timePart,
          xp: xp,
        ),
      );
    }

    final ordered = <String, List<_ParsedHistoryItem>>{};
    if (grouped.containsKey(pboGroup)) {
      ordered[pboGroup] = grouped[pboGroup]!;
    }
    for (final entry in grouped.entries) {
      if (entry.key != pboGroup) {
        ordered[entry.key] = entry.value;
      }
    }
    return ordered;
  }
}

class _DashboardMenuItem {
  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onTap;

  const _DashboardMenuItem({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
    required this.onTap,
  });
}

class _ParsedHistoryItem {
  final ActivityLog raw;
  final String iconType;
  final String typeLabel;
  final String cleanTitle;
  final String subtitleAndTime;
  final int xp;

  const _ParsedHistoryItem({
    required this.raw,
    required this.iconType,
    required this.typeLabel,
    required this.cleanTitle,
    required this.subtitleAndTime,
    required this.xp,
  });
}