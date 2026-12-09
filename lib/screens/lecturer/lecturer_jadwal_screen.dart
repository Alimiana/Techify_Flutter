
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/lecturer_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import 'lecturer_widgets.dart';

class LecturerJadwalScreen extends StatefulWidget {
  final TechfiyController controller;

  const LecturerJadwalScreen({
    super.key,
    required this.controller,
  });

  @override
  State<LecturerJadwalScreen> createState() =>
      _LecturerJadwalScreenState();
}

class _LecturerJadwalScreenState
    extends State<LecturerJadwalScreen> {
  static const List<String> _days = [
    'Semua',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  String _selectedDay = 'Semua';

  TechfiyController get c => widget.controller;

  List<LecturerClass> get _filteredClasses {
    final result = LecturerData.classes.where((item) {
      return _selectedDay == 'Semua' ||
          item.meta.dayId == _selectedDay;
    }).toList();

    result.sort((a, b) {
      final dayCompare = _dayOrder(a.meta.dayId)
          .compareTo(_dayOrder(b.meta.dayId));

      if (dayCompare != 0) return dayCompare;

      return _timeToMinutes(a.meta.timeRange)
          .compareTo(_timeToMinutes(b.meta.timeRange));
    });

    return result;
  }

  int _dayOrder(String day) {
    final index = _days.indexOf(day);
    return index < 0 ? 99 : index;
  }

  int _timeToMinutes(String value) {
    final match = RegExp(r'(\d{1,2}):(\d{2})')
        .firstMatch(value);

    if (match == null) return 0;

    return int.parse(match.group(1)!) * 60 +
        int.parse(match.group(2)!);
  }

  @override
  Widget build(BuildContext context) {
    final palette = LPalette.of(context);
    final classes = _filteredClasses;
    final totalStudents = LecturerData.totalStudents;

    final teachingDays = LecturerData.classes
        .map((item) => item.meta.dayId)
        .toSet()
        .length;

    return LPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.t('Jadwal Mengajar', 'Teaching Schedule'),
            style: lHeading(context, size: 24),
          ),

          const SizedBox(height: 6),

          Text(
            c.t(
              'Lihat jadwal mata kuliah, waktu, dan ruang perkuliahan yang Anda ampu.',
              'View the courses, times, and classrooms assigned to you.',
            ),
            style: lBody(context, size: 14),
          ),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth =
                  (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _summaryCard(
                      context,
                      icon: Icons.menu_book_rounded,
                      label: c.t(
                        'Total Mata Kuliah',
                        'Total Courses',
                      ),
                      value: '${LecturerData.classes.length}',
                      color: AppColors.primary,
                    ),
                  ),

                  SizedBox(
                    width: cardWidth,
                    child: _summaryCard(
                      context,
                      icon: Icons.calendar_month_rounded,
                      label: c.t(
                        'Hari Mengajar',
                        'Teaching Days',
                      ),
                      value: '$teachingDays',
                      color: const Color(0xFF2878B8),
                    ),
                  ),

                  SizedBox(
                    width: cardWidth,
                    child: _summaryCard(
                      context,
                      icon: Icons.groups_rounded,
                      label: c.t(
                        'Total Mahasiswa',
                        'Total Students',
                      ),
                      value: '$totalStudents',
                      color: const Color(0xFFB86A22),
                    ),
                  ),

                  SizedBox(
                    width: cardWidth,
                    child: _summaryCard(
                      context,
                      icon: Icons.access_time_rounded,
                      label: c.t(
                        'Jadwal Ditampilkan',
                        'Shown Schedules',
                      ),
                      value: '${classes.length}',
                      color: const Color(0xFF7952B8),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          Text(
            c.t('Filter Hari', 'Filter by Day'),
            style: lHeading(context, size: 16),
          ),

          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _days.map((day) {
                final selected = _selectedDay == day;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(day),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedDay = day;
                      });
                    },
                    selectedColor:
                    AppColors.primary.withValues(alpha: 0.14),
                    side: BorderSide(
                      color: selected
                          ? AppColors.primary
                          : palette.border,
                    ),
                    labelStyle: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? AppColors.primary
                          : palette.sub,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: Text(
                  _selectedDay == 'Semua'
                      ? c.t('Semua Jadwal', 'All Schedules')
                      : '${c.t('Jadwal Hari', 'Schedule for')} $_selectedDay',
                  style: lHeading(context, size: 17),
                ),
              ),

              LPill(
                text: '${classes.length} ${c.t('Kelas', 'Classes')}',
                color: AppColors.primary,
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (classes.isEmpty)
            LCard(
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 42,
                        color: palette.sub,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        c.t(
                          'Tidak ada jadwal pada hari ini',
                          'No schedule for this day',
                        ),
                        style: lHeading(context, size: 15),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        c.t(
                          'Silakan pilih hari yang lain.',
                          'Please select another day.',
                        ),
                        style: lBody(context),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...classes.map(
                  (item) => _scheduleCard(context, item),
            ),

          const SizedBox(height: 12),

          Text(
            c.t(
              '* Jadwal ditampilkan berdasarkan data mata kuliah pada aplikasi.',
              '* Schedules are based on the course data in this application.',
            ),
            style: lBody(context, size: 11),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        required Color color,
      }) {
    return LCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: lHeading(context, size: 21),
                ),

                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: lBody(context, size: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scheduleCard(
      BuildContext context,
      LecturerClass item,
      ) {
    final meta = item.meta;
    final palette = LPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LCard(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        meta.nameId,
                        style: lHeading(context, size: 14),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '${meta.code}  •  ${meta.sks} SKS',
                        style: lBody(context, size: 12),
                      ),
                    ],
                  ),
                ),

                LPill(
                  text: meta.dayId,
                  color: AppColors.primary,
                ),
              ],
            ),

            const SizedBox(height: 15),

            Divider(
              height: 1,
              color: palette.border,
            ),

            const SizedBox(height: 13),

            _detailRow(
              context,
              Icons.access_time_rounded,
              'Waktu',
              meta.timeRange,
            ),

            const SizedBox(height: 11),

            _detailRow(
              context,
              Icons.location_on_outlined,
              'Ruangan',
              meta.roomId,
            ),

            const SizedBox(height: 11),

            _detailRow(
              context,
              Icons.groups_outlined,
              'Mahasiswa',
              '${item.students.length} mahasiswa',
            ),

            const SizedBox(height: 11),

            _detailRow(
              context,
              Icons.person_outline_rounded,
              'Pengampu',
              meta.lecturer,
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
      BuildContext context,
      IconData icon,
      String label,
      String value,
      ) {
    final palette = LPalette.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: palette.accent,
        ),

        const SizedBox(width: 9),

        SizedBox(
          width: 82,
          child: Text(
            label,
            style: lBody(context, size: 12),
          ),
        ),

        Expanded(
          child: Text(
            value,
            style: lBody(
              context,
              size: 12,
              color: palette.title,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
