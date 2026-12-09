import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/lecturer_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import '../../services/attendance_qr_service.dart';
import 'lecturer_widgets.dart';


class LecturerDashboardView extends StatelessWidget {
  final TechfiyController controller;
  final void Function(int tabIndex) onNavigateTab;

  const LecturerDashboardView({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });


  void _openAttendanceDialog(BuildContext context) {
    final isEn = controller.isEnglish;
    final classes = LecturerData.classes;

    if (classes.isEmpty) {
      showLSnack(
        context,
        controller.t(
          'Belum ada kelas yang tersedia.',
          'No classes available.',
        ),
      );
      return;
    }

    var selected = classes.first;
    bool loading = false;

    AttendanceQrSession? session;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final p = LPalette.of(ctx);

        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              backgroundColor: p.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              title: Text(
                controller.t(
                  'Presensi QR Code',
                  'QR Code Attendance',
                ),
                style: lHeading(ctx),
              ),

              content: SizedBox(
                width: 380,

                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // PILIH MATA KULIAH

                      Text(
                        controller.t(
                          'Pilih kelas',
                          'Select class',
                        ),
                        style: lBody(ctx, size: 12.5),
                      ),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<LecturerClass>(
                        value: selected,
                        isExpanded: true,

                        decoration: InputDecoration(
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        items: classes.map((item) {
                          return DropdownMenuItem<LecturerClass>(
                            value: item,
                            child: Text(
                              '${item.code} · ${isEn ? item.course.titleEn : item.course.titleId}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),

                        onChanged: session != null || loading
                            ? null
                            : (value) {
                          if (value != null) {
                            setLocal(() {
                              selected = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 20),

                      // TAMPILAN SEBELUM QR DIBUAT

                      if (session == null) ...[
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: p.surfaceMuted,
                              borderRadius:
                              BorderRadius.circular(14),
                              border: Border.all(
                                color: p.border,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.qr_code_2_rounded,
                                  size: 65,
                                  color: p.accent,
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  controller.t(
                                    'QR Code Presensi',
                                    'Attendance QR Code',
                                  ),
                                  style: lHeading(
                                    ctx,
                                    size: 15,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  controller.t(
                                    'Tekan Mulai Sesi untuk membuat QR Code.',
                                    'Press Start Session to generate a QR Code.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: lBody(
                                    ctx,
                                    size: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          controller.t(
                            'QR Code berlaku selama 5 menit.',
                            'QR Code is valid for 5 minutes.',
                          ),
                          textAlign: TextAlign.center,
                          style: lBody(ctx, size: 12),
                        ),
                      ],

                      // TAMPILAN SETELAH QR DIBUAT

                      if (session != null) ...[
                        Center(
                          child: Text(
                            selected.code,
                            style: lHeading(
                              ctx,
                              size: 17,
                              color: p.accent,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                              BorderRadius.circular(14),
                              border: Border.all(
                                color: p.border,
                              ),
                            ),
                            child: QrImageView(
                              data: session!.qrData,
                              version: QrVersions.auto,
                              size: 230,
                              backgroundColor: Colors.white,
                              errorCorrectionLevel:
                              QrErrorCorrectLevel.H,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        Center(
                          child: Text(
                            controller.t(
                              'Tampilkan QR ini kepada mahasiswa.',
                              'Show this QR Code to students.',
                            ),
                            textAlign: TextAlign.center,
                            style: lBody(ctx, size: 12),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // JUMLAH MAHASISWA HADIR

                        StreamBuilder(
                          stream: AttendanceQrService
                              .watchAttendance(
                              session!.sessionId
                          ),

                          builder: (context, snapshot) {
                            final count =
                                snapshot.data?.docs.length ?? 0;

                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.10,
                                ),
                                borderRadius:
                                BorderRadius.circular(12),
                              ),

                              child: Column(
                                children: [
                                  Text(
                                    '$count',
                                    style: GoogleFonts
                                        .plusJakartaSans(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),

                                  Text(
                                    controller.t(
                                      'Mahasiswa Sudah Hadir',
                                      'Students Present',
                                    ),
                                    style: lBody(ctx),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        Text(
                          controller.t(
                            'Masa berlaku QR Code adalah 5 menit sejak sesi dibuat.',
                            'QR Code expires 5 minutes after creation.',
                          ),
                          textAlign: TextAlign.center,
                          style: lBody(ctx, size: 11),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // TOMBOL DIALOG

              actions: [
                TextButton(
                  onPressed: loading
                      ? null
                      : () async {
                    if (session != null) {
                      try {
                        await AttendanceQrService.closeSession(
                            session!.sessionId
                        );
                      } catch (e) {
                        if (ctx.mounted) {
                          showLSnack(
                            context,
                            'Gagal menutup sesi: $e',
                          );
                          return;
                        }
                      }
                    }

                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                    }
                  },

                  child: Text(
                    session == null
                        ? controller.t('Tutup', 'Close')
                        : controller.t(
                      'Akhiri Sesi',
                      'End Session',
                    ),
                  ),
                ),

                if (session == null)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),

                    onPressed: loading
                        ? null
                        : () async {
                      setLocal(() {
                        loading = true;
                      });

                      try {
                        final result =
                        await AttendanceQrService.createSession(
                          courseCode: selected.code,

                          courseName:
                          selected.course.titleId,

                          lecturerId:
                          controller.currentUser?.id ??
                              'lecturer',

                          lecturerName:
                          controller.currentUser?.name ??
                              'Dosen',
                        );

                        if (ctx.mounted) {
                          setLocal(() {
                            session = result;
                          });
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          showLSnack(
                            context,
                            'Gagal membuat QR Code: $e',
                          );
                        }
                      } finally {
                        if (ctx.mounted) {
                          setLocal(() {
                            loading = false;
                          });
                        }
                      }
                    },

                    child: loading
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      controller.t(
                        'Mulai Sesi',
                        'Start Session',
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);
    final isEn = controller.isEnglish;
    final isMobile = MediaQuery.of(context).size.width < 640;
    final name = controller.currentUser?.name ?? 'Dosen';

    final classes = LecturerData.classes;
    final submissions = LecturerData.submissions;
    final pending = submissions.where((s) => !s.isGraded).toList();
    final studentCount = LecturerData.totalStudents;
    final avgAttendance = classes.isEmpty
        ? 0
        : (classes.fold<int>(0, (a, c) => a + c.averageAttendance) /
                  classes.length)
              .round();

    final stats = [
      LStatCard(
        icon: Icons.school_outlined,
        label: controller.t('Kelas Diampu', 'Classes Taught'),
        value: '${classes.length}',
        color: AppColors.tealFg,
      ),
      LStatCard(
        icon: Icons.groups_outlined,
        label: controller.t('Total Mahasiswa', 'Total Students'),
        value: '$studentCount',
        color: AppColors.skyFg,
      ),
      LStatCard(
        icon: Icons.rate_review_outlined,
        label: controller.t('Perlu Dinilai', 'To Grade'),
        value: '${pending.length}',
        color: AppColors.amberFg,
      ),
      LStatCard(
        icon: Icons.how_to_reg_outlined,
        label: controller.t('Rata-rata Kehadiran', 'Avg. Attendance'),
        value: '$avgAttendance%',
        color: AppColors.emeraldFg,
      ),
    ];

    final actions = [
      _QuickAction(
        icon: Icons.qr_code_2_rounded,
        label: controller.t('Buka Presensi', 'Open Attendance'),
        color: AppColors.tealFg,
        onTap: () => _openAttendanceDialog(context),
      ),
      _QuickAction(
        icon: Icons.calendar_month_outlined,
        label: controller.t('Jadwal', 'Schedule'),
        color: AppColors.skyFg,
        onTap: () => onNavigateTab(2),
      ),
      _QuickAction(
        icon: Icons.grading_outlined,
        label: controller.t('Nilai Tugas', 'Grade Work'),
        color: AppColors.amberFg,
        onTap: () => onNavigateTab(4),
      ),
      _QuickAction(
        icon: Icons.campaign_outlined,
        label: controller.t('Pengumuman', 'Announce'),
        color: AppColors.violetFg,
        onTap: () => onNavigateTab(5),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Salam
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${isEn ? 'Hello,' : 'Halo,'} ${isMobile ? name.split(' ').first : name}',
                    style: lHeading(context, size: isMobile ? 22 : 24),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    controller.t(
                      'Ringkasan aktivitas mengajar Anda hari ini.',
                      'Your teaching summary for today.',
                    ),
                    style: lBody(context, size: 14),
                  ),
                ],
              ),
            ),
            LPill(
              text: controller.t('Mode Dosen', 'Lecturer Mode'),
              color: p.accent,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Statistik
        LayoutBuilder(
          builder: (context, box) {
            final cols = box.maxWidth >= 760 ? 4 : 2;
            const gap = 12.0;
            final w = (box.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: stats.map((s) => SizedBox(width: w, child: s)).toList(),
            );
          },
        ),
        const SizedBox(height: 24),

        // Aksi cepat
        LSectionHeader(title: controller.t('Menu Utama', 'Quick Actions')),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final cols = box.maxWidth >= 760 ? 4 : 2;
            const gap = 12.0;
            final w = (box.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: actions
                  .map((a) => SizedBox(width: w, child: a))
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 24),


        // Perlu dinilai
        LSectionHeader(
          title: controller.t('Perlu Dinilai', 'Awaiting Grades'),
          actionLabel: controller.t('Semua', 'See all'),
          onAction: () => onNavigateTab(3),
        ),
        const SizedBox(height: 8),
        if (pending.isEmpty)
          LCard(
            child: Text(
              controller.t(
                'Semua tugas sudah dinilai. Kerja bagus!',
                'All submissions are graded. Nice work!',
              ),
              style: lBody(context),
            ),
          )
        else
          ...pending
              .take(3)
              .map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: LCard(
                    onTap: () => onNavigateTab(3),
                    child: Row(
                      children: [
                        LAvatar(name: s.studentName),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.studentName,
                                style: lHeading(context, size: 13.5),
                              ),
                              Text(
                                isEn ? s.assignmentTitleEn : s.assignmentTitleId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: lBody(context, size: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          s.submittedLabel,
                          style: lBody(context, size: 11.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        const SizedBox(height: 14),

        // Aktivitas terbaru
        LSectionHeader(title: controller.t('Aktivitas Terbaru', 'Recent Activity')),
        const SizedBox(height: 8),
        LCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: controller.activities.take(4).map((a) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.history_rounded, size: 18, color: p.sub),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        a.localizedTitle(isEnglish: isEn),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: lBody(context, size: 13, color: p.title),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 12),
          Text(label, style: lHeading(context, size: 13.5)),
        ],
      ),
    );
  }
}
