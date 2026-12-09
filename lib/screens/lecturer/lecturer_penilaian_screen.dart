
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';

import '../../data/lecturer_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import 'lecturer_widgets.dart';
import 'grade_submission_dialog.dart';

enum _GradeFilter { all, pending, graded }

class LecturerPenilaianScreen extends StatefulWidget {
  final TechfiyController controller;

  const LecturerPenilaianScreen({
    super.key,
    required this.controller,
  });

  @override
  State<LecturerPenilaianScreen> createState() =>
      _LecturerPenilaianScreenState();
}

class _LecturerPenilaianScreenState
    extends State<LecturerPenilaianScreen> {
  _GradeFilter _filter = _GradeFilter.pending;

  TechfiyController get c => widget.controller;

  List<LecturerSubmission> get _filtered {
    final all = LecturerData.submissions;

    switch (_filter) {
      case _GradeFilter.all:
        return all;
      case _GradeFilter.pending:
        return all.where((s) => !s.isGraded).toList();
      case _GradeFilter.graded:
        return all.where((s) => s.isGraded).toList();
    }
  }

  // Membuka atau mengunduh file tugas mahasiswa.
  Future<void> _openSubmissionFile(
      LecturerSubmission sub,
      ) async {
    if (!sub.hasFile) {
      showLSnack(
        context,
        c.t(
          'Mahasiswa belum mengunggah file tugas.',
          'Student has not uploaded an assignment file.',
        ),
      );
      return;
    }

    try {
      if (sub.fileBytes == null) {
        throw Exception(
          'File hanya memiliki URL. Hubungkan URL penyimpanan terlebih dahulu.',
        );
      }

      await FilePicker.platform.saveFile(
        fileName: sub.fileName!,
        bytes: sub.fileBytes!,
      );
    } catch (e) {
      if (!mounted) return;

      showLSnack(
        context,
        'Gagal membuka file: $e',
      );
    }
  }

  // Dialog pemberian nilai.
  Future<void> _openGradeDialog(
      LecturerSubmission sub,
      ) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return GradeSubmissionDialog(
          studentName: sub.studentName,
          studentId: sub.nim,
          taskTitle: c.isEnglish
              ? sub.assignmentTitleEn
              : sub.assignmentTitleId,
          note: sub.note,
          fileName: sub.fileName ?? 'Belum ada file tugas',
          fileSize: sub.formattedFileSize,

          onOpenFile: () async {
            await _openSubmissionFile(sub);
          },

          onSave: (score, feedback) async {
            sub.score = score;
            sub.feedback = feedback;
          },
        );
      },
    );

    if (saved == true && mounted) {
      setState(() {});

      showLSnack(
        context,
        c.t(
          'Nilai untuk ${sub.studentName} berhasil disimpan.',
          'Grade for ${sub.studentName} saved successfully.',
        ),
      );
    }
  }

  // Filter kategori.
  Widget _filterChip(
      _GradeFilter filter,
      String label,
      LPalette palette,
      ) {
    final active = _filter == filter;

    return ChoiceChip(
      label: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: active ? palette.accent : palette.sub,
        ),
      ),
      selected: active,
      showCheckmark: false,
      selectedColor:
      AppColors.primary.withValues(alpha: 0.14),
      backgroundColor: palette.surface,
      side: BorderSide(
        color: active ? palette.accent : palette.border,
      ),
      onSelected: (_) {
        setState(() {
          _filter = filter;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);
    final isEn = c.isEnglish;
    final items = _filtered;

    final allCount = LecturerData.submissions.length;

    final pendingCount = LecturerData.submissions
        .where((s) => !s.isGraded)
        .length;

    final gradedCount = LecturerData.submissions
        .where((s) => s.isGraded)
        .length;

    return LPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.t('Penilaian Tugas', 'Assignment Grading'),
            style: lHeading(context, size: 22),
          ),

          const SizedBox(height: 5),

          Text(
            c.t(
              '$pendingCount pengumpulan menunggu penilaian dosen.',
              '$pendingCount submissions awaiting grading.',
            ),
            style: lBody(context, size: 14),
          ),

          const SizedBox(height: 18),

          // Ringkasan penilaian.
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  context,
                  title: c.t('Total Tugas', 'Total'),
                  count: allCount,
                  icon: Icons.assignment_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _summaryCard(
                  context,
                  title: c.t('Belum Dinilai', 'Pending'),
                  count: pendingCount,
                  icon: Icons.pending_actions,
                  color: AppColors.amberFg,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _summaryCard(
                  context,
                  title: c.t('Selesai', 'Graded'),
                  count: gradedCount,
                  icon: Icons.check_circle_outline,
                  color: AppColors.emeraldFg,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            c.t('Daftar Pengumpulan', 'Submission List'),
            style: lHeading(context, size: 16),
          ),

          const SizedBox(height: 10),

          // Filter.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _filterChip(
                _GradeFilter.pending,
                c.t('Perlu Dinilai', 'To Grade'),
                p,
              ),
              _filterChip(
                _GradeFilter.graded,
                c.t('Sudah Dinilai', 'Graded'),
                p,
              ),
              _filterChip(
                _GradeFilter.all,
                c.t('Semua', 'All'),
                p,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Daftar tugas mahasiswa.
          if (items.isEmpty)
            LCard(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 42,
                        color: p.sub,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        c.t(
                          'Belum ada pengumpulan tugas.',
                          'No assignment submissions.',
                        ),
                        style: lBody(context),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...items.map((s) {
              final course = LecturerData.classes.firstWhere(
                    (k) => k.code == s.courseCode,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LCard(
                  onTap: () => _openGradeDialog(s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          LAvatar(
                            name: s.studentName,
                            color: course.course.accentColor,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.studentName,
                                  style: lHeading(
                                    context,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'NIM: ${s.nim}',
                                  style: lBody(
                                    context,
                                    size: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (s.isGraded)
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${s.score}',
                                  style: lHeading(
                                    context,
                                    size: 22,
                                    color: AppColors.emeraldFg,
                                  ),
                                ),
                                Text(
                                  c.t('Dinilai', 'Graded'),
                                  style: lBody(
                                    context,
                                    size: 11,
                                  ),
                                ),
                              ],
                            )
                          else
                            LPill(
                              text: c.t(
                                'Belum Dinilai',
                                'Pending',
                              ),
                              color: AppColors.amberFg,
                            ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Text(
                        isEn
                            ? s.assignmentTitleEn
                            : s.assignmentTitleId,
                        style: lHeading(context, size: 13.5),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          LPill(
                            text: s.courseCode,
                            color: course.course.accentColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.submittedLabel,
                              style: lBody(
                                context,
                                size: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Informasi file tugas.
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.surfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: p.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.primary
                                    .withValues(alpha: 0.12),
                                borderRadius:
                                BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.picture_as_pdf_outlined,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.fileName ??
                                        c.t(
                                          'Belum ada file tugas',
                                          'No assignment file',
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: lHeading(
                                      context,
                                      size: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    s.hasFile
                                        ? s.formattedFileSize
                                        : c.t(
                                      'File belum diunggah',
                                      'File not uploaded',
                                    ),
                                    style: lBody(
                                      context,
                                      size: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            if (s.hasFile)
                              IconButton(
                                tooltip: c.t(
                                  'Unduh file tugas',
                                  'Download assignment',
                                ),
                                onPressed: () =>
                                    _openSubmissionFile(s),
                                icon: Icon(
                                  Icons.download_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Tombol penilaian.
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () =>
                              _openGradeDialog(s),
                          icon: Icon(
                            s.isGraded
                                ? Icons.edit_note
                                : Icons.rate_review_outlined,
                          ),
                          label: Text(
                            s.isGraded
                                ? c.t(
                              'Ubah Penilaian',
                              'Edit Grade',
                            )
                                : c.t(
                              'Periksa & Beri Nilai',
                              'Review & Grade',
                            ),
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  // Kartu ringkasan.
  Widget _summaryCard(
      BuildContext context, {
        required String title,
        required int count,
        required IconData icon,
        required Color color,
      }) {
    final p = LPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 21,
          ),
          const SizedBox(height: 10),
          Text(
            '$count',
            style: lHeading(
              context,
              size: 21,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: lBody(
              context,
              size: 10,
            ),
          ),
        ],
      ),
    );
  }
}
