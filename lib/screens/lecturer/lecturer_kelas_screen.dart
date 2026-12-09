import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/lecturer_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import 'lecturer_widgets.dart';

class LecturerKelasScreen extends StatefulWidget {
  final TechfiyController controller;

  const LecturerKelasScreen({super.key, required this.controller});

  @override
  State<LecturerKelasScreen> createState() => _LecturerKelasScreenState();
}

class _LecturerKelasScreenState extends State<LecturerKelasScreen> {
  LecturerClass? _selected;
  int _tab = 0; // 0 = Mahasiswa, 1 = Presensi

  TechfiyController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    return LPage(
      child: _selected == null ? _buildList(context) : _buildDetail(context),
    );
  }

  // ───────────────────────── Daftar kelas ─────────────────────────
  Widget _buildList(BuildContext context) {
    final isEn = c.isEnglish;
    final classes = LecturerData.classes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.t('Kelas Saya', 'My Classes'), style: lHeading(context, size: 22)),
        const SizedBox(height: 2),
        Text(
          c.t(
            'Pilih kelas untuk melihat mahasiswa dan mengisi presensi.',
            'Select a class to view students and record attendance.',
          ),
          style: lBody(context, size: 14),
        ),
        const SizedBox(height: 18),
        ...classes.map((cls) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LCard(
              onTap: () => setState(() {
                _selected = cls;
                _tab = 0;
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: cls.course.accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(cls.course.icon, color: cls.course.accentColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? cls.course.titleEn : cls.course.titleId,
                              style: lHeading(context, size: 15),
                            ),
                            Text(
                              '${cls.code} · ${cls.meta.sks} SKS',
                              style: lBody(context, size: 12),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: LPalette.of(context).sub,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _meta(context, Icons.calendar_today_outlined,
                          '${isEn ? cls.meta.dayEn : cls.meta.dayId}, ${cls.meta.timeRange}'),
                      _meta(context, Icons.place_outlined,
                          isEn ? cls.meta.roomEn : cls.meta.roomId),
                      _meta(context, Icons.groups_outlined,
                          '${cls.students.length} ${c.t('mahasiswa', 'students')}'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: cls.meta.attended / cls.meta.totalSessions,
                            minHeight: 6,
                            backgroundColor:
                                cls.course.accentColor.withValues(alpha: 0.12),
                            valueColor: AlwaysStoppedAnimation(
                              cls.course.accentColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${c.t('Pertemuan', 'Session')} ${cls.meta.attended}/${cls.meta.totalSessions}',
                        style: lBody(context, size: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _meta(BuildContext context, IconData icon, String text) {
    final p = LPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: p.sub),
        const SizedBox(width: 5),
        Flexible(child: Text(text, style: lBody(context, size: 12.5))),
      ],
    );
  }

  // ───────────────────────── Detail kelas ─────────────────────────
  Widget _buildDetail(BuildContext context) {
    final cls = _selected!;
    final isEn = c.isEnglish;
    final p = LPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LBackHeader(
          title: isEn ? cls.course.titleEn : cls.course.titleId,
          subtitle:
              '${cls.code} · ${isEn ? cls.meta.dayEn : cls.meta.dayId}, ${cls.meta.timeRange}',
          onBack: () => setState(() => _selected = null),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: p.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              _tabButton(context, 0, c.t('Mahasiswa', 'Students')),
              _tabButton(context, 1, c.t('Presensi', 'Attendance')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_tab == 0) _studentsTab(context, cls) else _attendanceTab(context, cls),
      ],
    );
  }

  Widget _tabButton(BuildContext context, int index, String label) {
    final p = LPalette.of(context);
    final active = _tab == index;
    return Expanded(
      child: Material(
        color: active ? p.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: () => setState(() => _tab = index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? p.accent : p.sub,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _studentsTab(BuildContext context, LecturerClass cls) {
    return Column(
      children: cls.students.map((s) {
        final low = s.attendancePercent < 75;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: LCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                LAvatar(name: s.name, color: cls.course.accentColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: lHeading(context, size: 13.5)),
                      Text('NIM ${s.nim}', style: lBody(context, size: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    LPill(
                      text: '${s.attendancePercent}% ${c.t('hadir', 'present')}',
                      color: low ? AppColors.roseFg : AppColors.emeraldFg,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${c.t('Nilai rata-rata', 'Avg. score')} ${s.avgScore}',
                      style: lBody(context, size: 11.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _attendanceTab(BuildContext context, LecturerClass cls) {
    final p = LPalette.of(context);
    final nextSession = cls.meta.attended + 1;

    Color colorFor(AttendanceStatus s) {
      switch (s) {
        case AttendanceStatus.hadir:
          return AppColors.emeraldFg;
        case AttendanceStatus.izin:
          return AppColors.skyFg;
        case AttendanceStatus.sakit:
          return AppColors.amberFg;
        case AttendanceStatus.alpha:
          return AppColors.roseFg;
      }
    }

    String labelFor(AttendanceStatus s) {
      switch (s) {
        case AttendanceStatus.hadir:
          return c.t('Hadir', 'Present');
        case AttendanceStatus.izin:
          return c.t('Izin', 'Excused');
        case AttendanceStatus.sakit:
          return c.t('Sakit', 'Sick');
        case AttendanceStatus.alpha:
          return c.t('Alpha', 'Absent');
      }
    }

    final counts = {
      for (final st in AttendanceStatus.values)
        st: cls.currentSession.values.where((v) => v == st).length,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${c.t('Presensi Pertemuan', 'Attendance for Session')} $nextSession',
          style: lHeading(context, size: 15),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AttendanceStatus.values
              .map(
                (st) => LPill(
                  text: '${labelFor(st)}: ${counts[st]}',
                  color: colorFor(st),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        ...cls.students.map((s) {
          final current = cls.currentSession[s.id] ?? AttendanceStatus.hadir;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      LAvatar(name: s.name, size: 32, color: cls.course.accentColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(s.name, style: lHeading(context, size: 13.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: AttendanceStatus.values.map((st) {
                      final active = current == st;
                      final col = colorFor(st);
                      return ChoiceChip(
                        label: Text(
                          labelFor(st),
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: active ? col : p.sub,
                          ),
                        ),
                        selected: active,
                        showCheckmark: false,
                        selectedColor: col.withValues(alpha: 0.14),
                        backgroundColor: p.surface,
                        side: BorderSide(color: active ? col : p.border),
                        onSelected: (_) =>
                            setState(() => cls.currentSession[s.id] = st),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.save_outlined, size: 18),
            label: Text(
              c.t('Simpan Presensi', 'Save Attendance'),
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
            onPressed: () => showLSnack(
              context,
              c.t(
                'Presensi pertemuan $nextSession tersimpan.',
                'Attendance for session $nextSession saved.',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
