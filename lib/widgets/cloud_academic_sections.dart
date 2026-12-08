import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/techfiy_controller.dart';
import '../theme/app_theme.dart';
import 'assignment_upload_sheet.dart';
import '../../widgets/cloud_academic_sections.dart';

// Letakkan di dalam children: [...] pada halaman Tugas / Materi Mahasiswa:
CloudAcademicFeedSection(controller: widget.controller),

/// Widget Real-Time Daftar Materi & Tugas dari Cloud Firestore untuk Halaman Mahasiswa
class CloudAcademicFeedSection extends StatelessWidget {
  final TechfiyController controller;
  final String? filterCourseName;

  const CloudAcademicFeedSection({
    super.key,
    required this.controller,
    this.filterCourseName,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    final studentId =
        controller.currentUser?.email ??
        controller.currentUser?.name ??
        'Alimiana';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. TUGAS AKTIF DARI DOSEN + STATUS NILAI MAHASISWA
        Text(
          'Tugas Kuliah (Live Cloud)',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        StreamBuilder <
            QuerySnapshot >>
                (
                  stream: FirebaseFirestore.instance
                      .collection('assignments')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, assignSnap) {
                    final allAssignments = assignSnap.data?.docs ?? [];
                    final assignments = filterCourseName == null
                        ? allAssignments
                        : allAssignments
                              .where(
                                (d) =>
                                    (d.data()['courseName'] ?? '') ==
                                    filterCourseName,
                              )
                              .toList();

                    if (assignments.isEmpty) {
                      return _EmptyCloudBox(
                        text: 'Belum ada tugas aktif dari dosen.',
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        subColor: subColor,
                      );
                    }

                    return StreamBuilder <
                        QuerySnapshot >>
                            (
                              stream: FirebaseFirestore.instance
                                  .collection('assignment_submissions')
                                  .where('studentId', isEqualTo: studentId)
                                  .snapshots(),
                              builder: (context, subSnap) {
                                final mySubs = <String, Map<String, dynamic>>{};
                                for (final doc in subSnap.data?.docs ?? []) {
                                  final data = doc.data();
                                  final aId = (data['assignmentId'] ?? '')
                                      .toString();
                                  if (aId.isNotEmpty) mySubs[aId] = data;
                                }

                                return Column(
                                  children: assignments.map((doc) {
                                    final d = doc.data();
                                    final title = (d['title'] ?? 'Tugas')
                                        .toString();
                                    final courseName =
                                        (d['courseName'] ?? 'Mata Kuliah')
                                            .toString();
                                    final desc = (d['description'] ?? '')
                                        .toString();
                                    final deadline = (d['deadline'] ?? '-')
                                        .toString();

                                    final submission = mySubs[doc.id];
                                    final isSubmitted = submission != null;
                                    final grade = submission?['grade'];
                                    final feedback =
                                        (submission?['lecturerFeedback'] ?? '')
                                            .toString();

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: surfaceColor,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: borderColor),
                                      ),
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
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  courseName,
                                                  style: GoogleFonts.dmSans(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: isDark
                                                        ? AppColors.darkPrimary
                                                        : AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                'Deadline: $deadline',
                                                style: GoogleFonts.dmSans(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                    0xFFD97706,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            title,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: titleColor,
                                            ),
                                          ),
                                          if (desc.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              desc,
                                              style: GoogleFonts.dmSans(
                                                fontSize: 12.5,
                                                color: subColor,
                                              ),
                                            ),
                                          ],
                                          if (isSubmitted) ...[
                                            const SizedBox(height: 10),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF10B981)
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.check_circle_rounded,
                                                    size: 16,
                                                    color: Color(0xFF10B981),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      grade != null
                                                          ? 'Dinilai Dosen: $grade/100${feedback.isNotEmpty ? ' · "$feedback"' : ''}'
                                                          : 'Terkumpul (${submission['fileName']}) · Menunggu nilai dosen',
                                                      style: GoogleFonts.dmSans(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: const Color(
                                                          0xFF10B981,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 12),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton.icon(
                                              onPressed: () =>
                                                  showAssignmentUploadSheet(
                                                    context: context,
                                                    controller: controller,
                                                    assignmentId: doc.id,
                                                    assignmentTitle: title,
                                                    courseName: courseName,
                                                  ),
                                              icon: const Icon(
                                                Icons.upload_file_rounded,
                                                size: 17,
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: isSubmitted
                                                    ? (isDark
                                                          ? AppColors
                                                                .darkSurfaceElevated
                                                          : const Color(
                                                              0xFFF1F5F9,
                                                            ))
                                                    : AppColors.primary,
                                                foregroundColor: isSubmitted
                                                    ? titleColor
                                                    : Colors.white,
                                                elevation: 0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              label: Text(
                                                isSubmitted
                                                    ? 'Kumpulkan Ulang / Lihat File'
                                                    : 'Kumpulkan Tugas (File Manager / Drive)',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            );
                  },
                ),

        const SizedBox(height: 20),

        // 2. MATERI / MODUL YANG DIUNGGAH DOSEN
        Text(
          'Materi & Modul Terbaru',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        StreamBuilder <
            QuerySnapshot >>
                (
                  stream: FirebaseFirestore.instance
                      .collection('materials')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, matSnap) {
                    final allMaterials = matSnap.data?.docs ?? [];
                    final materials = filterCourseName == null
                        ? allMaterials
                        : allMaterials
                              .where(
                                (d) =>
                                    (d.data()['courseName'] ?? '') ==
                                    filterCourseName,
                              )
                              .toList();

                    if (materials.isEmpty) {
                      return _EmptyCloudBox(
                        text: 'Belum ada modul materi yang diunggah dosen.',
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        subColor: subColor,
                      );
                    }

                    return Column(
                      children: materials.map((doc) {
                        final d = doc.data();
                        final title = (d['title'] ?? 'Materi').toString();
                        final courseName = (d['courseName'] ?? 'Mata Kuliah')
                            .toString();
                        final desc = (d['description'] ?? '').toString();
                        final fileUrl = (d['fileUrl'] ?? '').toString();
                        final fileName = (d['fileName'] ?? 'Unduh Modul')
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
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.menu_book_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      courseName,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    Text(
                                      title,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                    if (desc.isNotEmpty)
                                      Text(
                                        desc,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.dmSans(
                                          fontSize: 12,
                                          color: subColor,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (fileUrl.isNotEmpty)
                                IconButton(
                                  tooltip: fileName,
                                  onPressed: () async {
                                    final uri = Uri.tryParse(fileUrl);
                                    if (uri != null) {
                                      await launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.download_rounded,
                                    color: AppColors.primary,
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
    );
  }
}

class _EmptyCloudBox extends StatelessWidget {
  final String text;
  final Color surfaceColor;
  final Color borderColor;
  final Color subColor;

  const _EmptyCloudBox({
    required this.text,
    required this.surfaceColor,
    required this.borderColor,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
        style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
      ),
    );
  }
}
