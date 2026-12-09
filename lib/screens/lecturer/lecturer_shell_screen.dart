
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import '../dashboard/discussion_screen.dart';
import 'lecturer_dashboard_view.dart';
import 'lecturer_kelas_screen.dart';
import 'lecturer_jadwal_screen.dart';
import 'lecturer_materi_screen.dart';
import 'lecturer_penilaian_screen.dart';
import 'lecturer_profile_screen.dart';
import 'lecturer_widgets.dart';

class LecturerShellScreen extends StatefulWidget {
  final TechfiyController controller;

  const LecturerShellScreen({
    super.key,
    required this.controller,
  });

  @override
  State<LecturerShellScreen> createState() =>
      _LecturerShellScreenState();
}

class _NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _NavItem(
      this.icon,
      this.selectedIcon,
      this.label,
      );
}

class _LecturerShellScreenState
    extends State<LecturerShellScreen> {

  // 0 = Dashboard
  // 1 = Kelas
  // 2 = Jadwal
  // 3 = Materi
  // 4 = Penilaian
  // 5 = Diskusi
  // 6 = Profil

  int _index = 0;

  TechfiyController get c => widget.controller;

  // =========================
  // MENU NAVIGASI
  // =========================

  List<_NavItem> get _items => [
    const _NavItem(
      Icons.grid_view_outlined,
      Icons.grid_view_rounded,
      'Dashboard',
    ),
    _NavItem(
      Icons.school_outlined,
      Icons.school,
      c.t('Kelas', 'Classes'),
    ),
    _NavItem(
      Icons.calendar_month_outlined,
      Icons.calendar_month_rounded,
      c.t('Jadwal', 'Schedule'),
    ),
    _NavItem(
      Icons.menu_book_outlined,
      Icons.menu_book,
      c.t('Materi', 'Materials'),
    ),
    _NavItem(
      Icons.grading_outlined,
      Icons.grading,
      c.t('Nilai', 'Grading'),
    ),
    _NavItem(
      Icons.chat_bubble_outline_rounded,
      Icons.chat_bubble_rounded,
      c.t('Diskusi', 'Discussion'),
    ),
    _NavItem(
      Icons.person_outline_rounded,
      Icons.person_rounded,
      c.t('Profil', 'Profile'),
    ),
  ];

  // =========================
  // PILIH MENU
  // =========================

  void _select(int i) {
    if (i < 0 || i >= _items.length) return;

    setState(() {
      _index = i;
    });
  }

  // =========================
  // HALAMAN SESUAI MENU
  // =========================

  Widget _body() {
    switch (_index) {
      case 1:
        return LecturerKelasScreen(
          controller: c,
        );

      case 2:
        return LecturerJadwalScreen(
          controller: c,
        );

      case 3:
        return LecturerMateriScreen(
          controller: c,
        );

      case 4:
        return LecturerPenilaianScreen(
          controller: c,
        );

      case 5:
        return DiscussionScreen(
          controller: c,
        );

      case 6:
        return LecturerProfilePage(
          controller: c,
        );

      default:
        return LPage(
          child: LecturerDashboardView(
            controller: c,
            onNavigateTab: _select,
          ),
        );
    }
  }

  // =========================
  // TAMPILAN UTAMA
  // =========================

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);

    final isDesktop =
        MediaQuery.of(context).size.width >= 860;

    final items = _items;

    final name = c.currentUser?.name ??
        c.t('Akun Dosen', 'Lecturer Account');

    final initials = name.trim().length >= 2
        ? name.trim().substring(0, 2).toUpperCase()
        : 'DS';

    // =========================
    // TAMPILAN MOBILE
    // =========================

    if (!isDesktop) {
      return Scaffold(
        backgroundColor: p.canvas,

        appBar: AppBar(
          backgroundColor: p.surface,
          elevation: 0,
          scrolledUnderElevation: 0,

          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: p.border,
            ),
          ),

          title: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                items[_index].label,
                style: lHeading(context),
              ),
              Text(
                c.t(
                  'Portal Dosen',
                  'Lecturer Portal',
                ),
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: p.sub,
                ),
              ),
            ],
          ),
        ),

        body: _body(),

        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          backgroundColor: p.surface,

          indicatorColor:
          AppColors.primary.withValues(alpha: 0.14),

          labelBehavior:
          NavigationDestinationLabelBehavior.alwaysShow,

          destinations: items.map((e) {
            return NavigationDestination(
              icon: Icon(
                e.icon,
                color: p.sub,
              ),
              selectedIcon: Icon(
                e.selectedIcon,
                color: p.accent,
              ),
              label: e.label,
            );
          }).toList(),
        ),
      );
    }

    // =========================
    // TAMPILAN DESKTOP / WEB
    // =========================

    return Scaffold(
      backgroundColor: p.canvas,

      body: Row(
        children: [

          // =========================
          // SIDEBAR
          // =========================

          Container(
            width: 224,

            decoration: BoxDecoration(
              color: p.surface,
              border: Border(
                right: BorderSide(
                  color: p.border,
                ),
              ),
            ),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // LOGO TECHIFY

                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    18,
                    16,
                    18,
                    16,
                  ),

                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,

                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius:
                          BorderRadius.circular(8),
                        ),

                        child: Center(
                          child: Text(
                            'T',
                            style:
                            GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Techify',
                              style: lHeading(context),
                            ),

                            Text(
                              c.t(
                                'Portal Dosen',
                                'Lecturer Portal',
                              ),
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: p.sub,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // =========================
                // MENU SIDEBAR
                // =========================

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                  ),

                  child: Column(
                    children: List.generate(
                      items.length,
                          (i) {
                        final item = items[i];
                        final active = _index == i;

                        final fg =
                        active ? p.accent : p.sub;

                        return Padding(
                          padding:
                          const EdgeInsets.only(bottom: 4),

                          child: Material(
                            color: active
                                ? AppColors.primary.withValues(
                              alpha: p.isDark
                                  ? 0.24
                                  : 0.10,
                            )
                                : Colors.transparent,

                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(10),
                            ),

                            child: InkWell(
                              onTap: () => _select(i),

                              borderRadius:
                              BorderRadius.circular(10),

                              child: Padding(
                                padding:
                                const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),

                                child: Row(
                                  children: [
                                    Icon(
                                      active
                                          ? item.selectedIcon
                                          : item.icon,
                                      size: 18,
                                      color: fg,
                                    ),

                                    const SizedBox(width: 11),

                                    Text(
                                      item.label,

                                      style: GoogleFonts
                                          .plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: fg,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const Spacer(),

                // =========================
                // PROFIL DOSEN
                // =========================

                Divider(
                  height: 1,
                  color: p.border,
                ),

                Padding(
                  padding: const EdgeInsets.all(12),

                  child: InkWell(
                    onTap: () => _select(6),

                    borderRadius:
                    BorderRadius.circular(10),

                    child: Padding(
                      padding: const EdgeInsets.all(6),

                      child: Row(
                        children: [

                          CircleAvatar(
                            radius: 17,
                            backgroundColor:
                            AppColors.primary,

                            backgroundImage:
                            LecturerProfileStore.photoBytes !=
                                null
                                ? MemoryImage(
                              LecturerProfileStore
                                  .photoBytes!,
                            )
                                : null,

                            child:
                            LecturerProfileStore.photoBytes ==
                                null
                                ? Text(
                              initials,
                              style: GoogleFonts
                                  .plusJakartaSans(
                                fontSize: 12,
                                fontWeight:
                                FontWeight.w700,
                                color: Colors.white,
                              ),
                            )
                                : null,
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,

                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow:
                                  TextOverflow.ellipsis,
                                  style: lHeading(
                                    context,
                                    size: 12.5,
                                  ),
                                ),

                                Text(
                                  c.t(
                                    'Dosen',
                                    'Lecturer',
                                  ),
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    color: p.sub,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // =========================
          // KONTEN UTAMA
          // =========================

          Expanded(
            child: Column(
              children: [

                Container(
                  height: 54,
                  width: double.infinity,

                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 28,
                  ),

                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: p.border,
                      ),
                    ),
                  ),

                  child: Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      'Pendidikan Teknologi Informasi',

                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: p.sub,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: _body(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
