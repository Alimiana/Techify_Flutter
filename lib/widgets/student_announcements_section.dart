import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/techfiy_controller.dart';
import '../theme/app_theme.dart';
import 'techfiy_skeleton.dart';

typedef AnnouncementJsonMap = Map<String, dynamic>;
typedef AnnouncementSnapshot = QuerySnapshot<AnnouncementJsonMap>;

class StudentAnnouncementsSection extends StatelessWidget {
  final TechfiyController controller;

  const StudentAnnouncementsSection({super.key, required this.controller});

  bool _isForStudent(String rawTarget) {
    final t = rawTarget.trim().toLowerCase();
    return t.isEmpty ||
        t == 'all' ||
        t.contains('semua') ||
        t.contains('mahasiswa') ||
        t.contains('student');
  }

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

    return StreamBuilder<AnnouncementSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('announcements')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Text(
              'Gagal memuat pengumuman: ${snapshot.error}',
              style: GoogleFonts.dmSans(
                fontSize: 12.5,
                color: const Color(0xFFDC2626),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TechfiySkeletonBox(width: 190, height: 16),
                SizedBox(height: 12),
                TechfiySkeletonBox(height: 68, borderRadius: 12),
              ],
            ),
          );
        }

        final docs = (snapshot.data?.docs ?? []).where((doc) {
          final data = doc.data();
          final target = (data['targetRole'] ?? data['target'] ?? 'all')
              .toString();
          return _isForStudent(target);
        }).toList();

        docs.sort((a, b) {
          final tsA = a.data()['createdAt'] as Timestamp?;
          final tsB = b.data()['createdAt'] as Timestamp?;
          final msA = tsA?.millisecondsSinceEpoch ?? 0;
          final msB = tsB?.millisecondsSinceEpoch ?? 0;
          return msB.compareTo(msA);
        });

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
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
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.tealBg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.campaign_rounded,
                      size: 18,
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEn ? 'Academic Announcements' : 'Pengumuman Akademik',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : const Color(0xFFCCFBF1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${docs.length}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkPrimary
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (docs.isEmpty)
                Text(
                  isEn
                      ? 'No announcements from administration yet.'
                      : 'Belum ada pengumuman akademik terbaru.',
                  style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                )
              else
                ...docs.map((doc) {
                  final data = doc.data();
                  final title = (data['title'] ?? 'Pengumuman').toString();
                  final body =
                      (data['body'] ?? data['content'] ?? data['message'] ?? '')
                          .toString();

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        if (body.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            body,
                            style: GoogleFonts.dmSans(
                              fontSize: 12.5,
                              height: 1.45,
                              color: subColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
