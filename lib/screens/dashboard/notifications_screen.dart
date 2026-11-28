import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  final TechfiyController controller;
  final VoidCallback? onBack;
  final VoidCallback? onOpenPretest;
  final VoidCallback? onOpenDiskusi;
  final VoidCallback? onOpenDiscussionTab;

  const NotificationsScreen({
    super.key,
    required this.controller,
    this.onBack,
    this.onOpenPretest,
    this.onOpenDiskusi,
    this.onOpenDiscussionTab,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final List<_NotificationItem> _items;

  @override
  void initState() {
    super.initState();
    _items = [
      const _NotificationItem(
        id: 'notif_pretest_pbo',
        titleId: 'Pretest PBO Tersedia',
        titleEn: 'OOP Pretest Available',
        bodyId: 'Selesaikan Pretest Pemrograman Berorientasi Objek sebelum kuliah Senin dimulai (+40 XP).',
        bodyEn: 'Complete the Object-Oriented Programming Pretest before Monday\'s lecture starts (+40 XP).',
        timeId: '15 mnt lalu',
        timeEn: '15 mins ago',
        targetType: 'pretest',
      ),
      const _NotificationItem(
        id: 'notif_diskusi_dosen',
        titleId: 'Balasan Baru dari Dr. Andi Saputra',
        titleEn: 'New Reply from Dr. Andi Saputra',
        bodyId: 'Dosen menanggapi diskusi Bab 3 Enkapsulasi di forum Pemrograman Berorientasi Objek.',
        bodyEn: 'The lecturer replied to the Chapter 3 Encapsulation thread in the Object-Oriented Programming forum.',
        timeId: '1 jam lalu',
        timeEn: '1 hour ago',
        targetType: 'diskusi',
      ),
    ];
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.maybePop(context);
    }
  }

  void _handleItemTap(_NotificationItem item) {
    if (item.targetType == 'pretest' && widget.onOpenPretest != null) {
      widget.onOpenPretest!();
      return;
    }
    if (item.targetType == 'diskusi') {
      final openDiskusi = widget.onOpenDiscussionTab ?? widget.onOpenDiskusi;
      if (openDiskusi != null) {
        openDiskusi();
        return;
      }
    }

    final isEn = widget.controller.isEnglish;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isEn ? item.titleEn : item.titleId,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          isEn ? item.bodyEn : item.bodyId,
          style: GoogleFonts.dmSans(
            fontSize: 13.5,
            height: 1.5,
            color: const Color(0xFF475569),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              isEn ? 'Close' : 'Tutup',
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 600;

    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final bodyColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF475569);

    return Container(
      color: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 24,
          isMobile ? 16 : 24,
          isMobile ? 16 : 24,
          32,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Tombol Kembali + Judul Notifikasi
                Row(
                  children: [
                    Material(
                      color: surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: borderColor),
                      ),
                      child: InkWell(
                        onTap: _handleBack,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? 'Notifications' : 'Notifikasi',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isMobile ? 19 : 21,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isEn
                                ? 'All notifications have been read'
                                : 'Semua notifikasi telah dibaca',
                            style: GoogleFonts.dmSans(
                              fontSize: 12.5,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Daftar Kartu Notifikasi
                ...List.generate(_items.length, (index) {
                  final item = _items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: borderColor),
                      ),
                      child: InkWell(
                        onTap: () => _handleItemTap(item),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: EdgeInsets.all(isMobile ? 16 : 18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Ikon Lonceng di Kotak Abu-abu Lembut
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.notifications_none_rounded,
                                    size: 19,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : const Color(0xFF475569),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              // Konten Teks Notifikasi
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isEn ? item.titleEn : item.titleId,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isEn ? item.bodyEn : item.bodyId,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: bodyColor,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      isEn ? item.timeEn : item.timeId,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 11.5,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Panah Kanan Tipis
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: Color(0xFF94A3B8),
                                ),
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
    );
  }
}

class _NotificationItem {
  final String id;
  final String titleId;
  final String titleEn;
  final String bodyId;
  final String bodyEn;
  final String timeId;
  final String timeEn;
  final String targetType;

  const _NotificationItem({
    required this.id,
    required this.titleId,
    required this.titleEn,
    required this.bodyId,
    required this.bodyEn,
    required this.timeId,
    required this.timeEn,
    required this.targetType,
  });
}
