import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/techfiy_controller.dart';
import '../theme/app_theme.dart';
import 'techfiy_skeleton.dart';

typedef AdminJsonMap = Map<String, dynamic>;
typedef AdminQuerySnapshot = QuerySnapshot<AdminJsonMap>;

class AdminOverviewSection extends StatelessWidget {
  final TechfiyController controller;
  final FirebaseFirestore db;
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<String>? onNavigateUsersWithRole;
  final VoidCallback? onQuickAddUser;
  final VoidCallback? onQuickAddCourse;
  final VoidCallback? onQuickAddAnnouncement;

  const AdminOverviewSection({
    super.key,
    required this.controller,
    required this.db,
    required this.onNavigateTab,
    this.onNavigateUsersWithRole,
    this.onQuickAddUser,
    this.onQuickAddCourse,
    this.onQuickAddAnnouncement,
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

    return StreamBuilder<AdminQuerySnapshot>(
      stream: db.collection('users').snapshots(),
      builder: (context, usersSnap) {
        if (usersSnap.connectionState == ConnectionState.waiting &&
            !usersSnap.hasData) {
          return const TechfiyAdminOverviewSkeleton();
        }

        final userDocs = usersSnap.data?.docs ?? [];
        int mahasiswaCount = 0;
        int dosenCount = 0;
        int totalXp = 0;

        for (final doc in userDocs) {
          final data = doc.data();
          final role = (data['role'] ?? 'mahasiswa').toString().toLowerCase();
          final isActive = data['isActive'] != false;
          if (role == 'mahasiswa') {
            mahasiswaCount++;
            totalXp += (data['xp'] as num?)?.toInt() ?? 0;
          } else if (role == 'dosen' && isActive) {
            dosenCount++;
          }
        }

        final avgXp = mahasiswaCount == 0
            ? 0
            : (totalXp / mahasiswaCount).round();

        return StreamBuilder<AdminQuerySnapshot>(
          stream: db.collection('courses').snapshots(),
          builder: (context, coursesSnap) {
            final courseCount = coursesSnap.data?.docs.length ?? 0;

            return StreamBuilder<AdminQuerySnapshot>(
              stream: db.collection('discussions').snapshots(),
              builder: (context, discSnap) {
                final discussionCount = discSnap.data?.docs.length ?? 0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn
                          ? 'Academic System Statistics'
                          : 'Statistik Sistem Akademik',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn
                          ? 'Real-time data synchronized with Cloud Firestore (click a card to manage)'
                          : 'Data real-time tersinkronisasi langsung dengan Cloud Firestore (klik kartu untuk mengelola)',
                      style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 680;
                        final cards = [
                          _ClickableStatCard(
                            icon: Icons.school_rounded,
                            iconBg: const Color(0xFFE0F2FE),
                            iconColor: const Color(0xFF0284C7),
                            value: '$mahasiswaCount',
                            label: isEn ? 'Students' : 'Mahasiswa',
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                            onTap: () => onNavigateUsersWithRole != null
                                ? onNavigateUsersWithRole!('Mahasiswa')
                                : onNavigateTab(1),
                          ),
                          _ClickableStatCard(
                            icon: Icons.co_present_rounded,
                            iconBg: const Color(0xFFCCFBF1),
                            iconColor: AppColors.primary,
                            value: '$dosenCount',
                            label: isEn ? 'Active Lecturers' : 'Dosen Aktif',
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                            onTap: () => onNavigateUsersWithRole != null
                                ? onNavigateUsersWithRole!('Dosen')
                                : onNavigateTab(1),
                          ),
                          _ClickableStatCard(
                            icon: Icons.menu_book_rounded,
                            iconBg: const Color(0xFFF3E8FF),
                            iconColor: const Color(0xFF7C3AED),
                            value: '$courseCount',
                            label: isEn ? 'Courses' : 'Mata Kuliah',
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                            onTap: () => onNavigateTab(2),
                          ),
                          _ClickableStatCard(
                            icon: Icons.forum_rounded,
                            iconBg: const Color(0xFFFEF3C7),
                            iconColor: const Color(0xFFD97706),
                            value: '$discussionCount',
                            label: isEn
                                ? 'Active Discussions'
                                : 'Diskusi Aktif',
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                            onTap: () => onNavigateTab(3),
                          ),
                        ];

                        if (isNarrow) {
                          return GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.45,
                            children: cards,
                          );
                        }

                        return Row(
                          children: List.generate(cards.length, (idx) {
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: idx < cards.length - 1 ? 12 : 0,
                                ),
                                child: cards[idx],
                              ),
                            );
                          }),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    Material(
                      color: surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: borderColor),
                      ),
                      child: InkWell(
                        onTap: () => onNavigateUsersWithRole != null
                            ? onNavigateUsersWithRole!('Mahasiswa')
                            : onNavigateTab(1),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCCFBF1),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.insights_rounded,
                                  color: AppColors.primary,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isEn
                                          ? 'Average Student Activity & XP'
                                          : 'Rata-Rata Keaktifan & XP Mahasiswa',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isEn
                                          ? 'Average $avgXp XP per student from $mahasiswaCount registered accounts.'
                                          : 'Rata-rata $avgXp XP per mahasiswa dari total $mahasiswaCount akun terdaftar.',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12.5,
                                        color: subColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: subColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn
                                ? 'Admin Quick Workflow'
                                : 'Alur Kerja Cepat Admin',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '1. Buka "Pengguna & Role" untuk mengatur hak akses Dosen/Admin atau mengelola Whitelist NIM mahasiswa.\n'
                            '2. Buka "Mata Kuliah" untuk menambahkan mata kuliah baru, jadwal, dan menetapkan Dosen pengampunya.\n'
                            '3. Buka "Moderasi & Info" untuk mengirim pengumuman akademik atau memantau forum diskusi kelas.',
                            style: GoogleFonts.dmSans(
                              fontSize: 12.5,
                              height: 1.55,
                              color: subColor,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed:
                                    onQuickAddUser ?? () => onNavigateTab(1),
                                icon: const Icon(
                                  Icons.person_add_alt_1_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  isEn ? 'Manage Users' : 'Kelola Pengguna',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed:
                                    onQuickAddCourse ?? () => onNavigateTab(2),
                                icon: const Icon(
                                  Icons.add_box_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  isEn ? 'Manage Courses' : 'Kelola Mata Kuliah',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed:
                                    onQuickAddAnnouncement ??
                                    () => onNavigateTab(3),
                                icon: const Icon(
                                  Icons.campaign_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  isEn
                                      ? 'Send Announcement'
                                      : 'Kirim Pengumuman',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ClickableStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String label;
  final Color surfaceColor;
  final Color borderColor;
  final Color titleColor;
  final Color subColor;
  final VoidCallback onTap;

  const _ClickableStatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.surfaceColor,
    required this.borderColor,
    required this.titleColor,
    required this.subColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 18, color: iconColor),
                  ),
                  Icon(Icons.arrow_outward_rounded, size: 16, color: subColor),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}