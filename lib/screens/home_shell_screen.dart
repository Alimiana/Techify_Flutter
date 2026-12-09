
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/activity_log.dart';
import '../models/user_profile.dart';
import '../state/history_navigation_service.dart';
import '../state/techfiy_controller.dart';
import '../theme/app_theme.dart';
import 'admin/admin_dashboard_screen.dart';
import 'dashboard/dashboard_view.dart';
import 'dashboard/discussion_screen.dart';
import 'dashboard/kelas_screen.dart';
import 'dashboard/manual_book_screen.dart';
import 'dashboard/materi_screen.dart';
import 'dashboard/notifications_screen.dart';
import 'dashboard/profile_screen.dart';
import 'dashboard/quiz_selection_screen.dart';
import 'dashboard/video_learning_screen.dart';
import 'dashboard/xp_detail_screen.dart';

dynamic _openExternalBrowserTab(String url, String target) => null;

enum _DashboardSubPage {
  none,
  xpDetail,
  notifications,
  pretest,
  video,
  posttest,
  manualBook,
}

class HomeShellScreen extends StatefulWidget {
  final TechfiyController controller;

  const HomeShellScreen({super.key, required this.controller});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  // 0 = Dashboard, 1 = Kelas, 2 = Materi, 3 = Diskusi, 4 = Profil
  int _currentIndex = 0;
  _DashboardSubPage _subPage = _DashboardSubPage.none;
  bool _openMateriAssignmentsTab = false;
  bool _localDarkOverride = false;

  // State deep-link otomatis ketika item Riwayat diklik
  String? _targetCourseCode;
  int? _targetChapterNumber;
  bool _openQuizResultDirectly = false;
  bool _openKelasHistoryDirectly = false;

  TechfiyController get c => widget.controller;

  int get _xp => c.currentUser?.xp ?? 325;

  int get _level {
    if (_xp < 200) return 1;
    if (_xp < 450) return 2;
    if (_xp < 750) return 3;
    if (_xp < 1100) return 4;
    return 5 + ((_xp - 1100) ~/ 400);
  }

  int get _levelStartXp {
    switch (_level) {
      case 1:
        return 0;
      case 2:
        return 200;
      case 3:
        return 450;
      case 4:
        return 750;
      default:
        return 1100 + ((_level - 5) * 400);
    }
  }

  int get _nextLevelXp {
    switch (_level) {
      case 1:
        return 200;
      case 2:
        return 450;
      case 3:
        return 750;
      case 4:
        return 1100;
      default:
        return _levelStartXp + 400;
    }
  }

  int get _xpToNextLevel =>
      (_nextLevelXp - _xp).clamp(0, _nextLevelXp - _levelStartXp);

  double get _levelProgress {
    final span = (_nextLevelXp - _levelStartXp).clamp(1, 999999);
    return ((_xp - _levelStartXp) / span).clamp(0.0, 1.0);
  }

  void _selectMainTab(int index, {bool openAssignmentsTab = false}) {
    setState(() {
      _currentIndex = index;
      _subPage = _DashboardSubPage.none;
      _openMateriAssignmentsTab = openAssignmentsTab;
      _targetCourseCode = null;
      _targetChapterNumber = null;
      _openQuizResultDirectly = false;
      _openKelasHistoryDirectly = false;
    });
  }

  void _routeFromHistoryItem(ActivityLog item) {
    final target = HistoryNavigationService.resolve(
      item,
      isEnglish: c.isEnglish,
      customYoutubeUrls: VideoLearningScreen.customChapterUrls,
    );

    switch (target.type) {
      case HistoryTargetType.pretestResult:
        setState(() {
          _currentIndex = 0;
          _subPage = _DashboardSubPage.pretest;
          _targetCourseCode = target.courseCode;
          _targetChapterNumber = target.chapterNumber;
          _openQuizResultDirectly = true;
        });
        break;

      case HistoryTargetType.posttestResult:
        setState(() {
          _currentIndex = 0;
          _subPage = _DashboardSubPage.posttest;
          _targetCourseCode = target.courseCode;
          _targetChapterNumber = target.chapterNumber;
          _openQuizResultDirectly = true;
        });
        break;

      case HistoryTargetType.materiChapter:
        setState(() {
          _currentIndex = 2;
          _subPage = _DashboardSubPage.none;
          _openMateriAssignmentsTab = false;
          _targetCourseCode = target.courseCode;
          _targetChapterNumber = target.chapterNumber;
        });
        break;

      case HistoryTargetType.tugasDetail:
        setState(() {
          _currentIndex = 2;
          _subPage = _DashboardSubPage.none;
          _openMateriAssignmentsTab = true;
          _targetCourseCode = target.courseCode;
          _targetChapterNumber = null;
        });
        break;

      case HistoryTargetType.videoYoutube:
        final url = target.youtubeUrl ?? 'https://www.youtube.com';
        _openExternalBrowserTab(url, '_blank');
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF0F172A),
            content: Text(
              c.isEnglish
                  ? 'Opening YouTube video from history...'
                  : 'Membuka video YouTube sesuai riwayat...',
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        );
        break;

      case HistoryTargetType.presensiHistory:
        setState(() {
          _currentIndex = 1;
          _subPage = _DashboardSubPage.none;
          _targetCourseCode = target.courseCode;
          _openKelasHistoryDirectly = true;
        });
        break;

      case HistoryTargetType.discussion:
        _selectMainTab(3);
        break;

      case HistoryTargetType.xpOverview:
        setState(() {
          _currentIndex = 0;
          _subPage = _DashboardSubPage.xpDetail;
        });
        break;
    }
  }

  void _handleToggleLanguage() {
    try {
      (c as dynamic).toggleLanguage();
    } catch (_) {
      try {
        (c as dynamic).setLanguage(!c.isEnglish);
      } catch (_) {}
    }
    setState(() {});
  }

  void _handleToggleDarkMode(bool value) {
    setState(() {
      _localDarkOverride = value;
    });
    if ((c.themeMode == ThemeMode.dark) != value) {
      c.toggleTheme();
    }
  }

  Future<void> _handleLogout() async {
    try {
      await c.logout();
    } catch (_) {
      if (mounted) {
        Navigator.of(context).maybePop();
      }
    }
  }

  String _activeSectionTitle(bool isEn) {
    switch (_currentIndex) {
      case 0:
        return 'Dashboard';
      case 1:
        return isEn ? 'Classes' : 'Kelas';
      case 2:
        return isEn ? 'Materials' : 'Materi';
      case 3:
        return isEn ? 'Discussion' : 'Diskusi';
      case 4:
        return isEn ? 'Profile' : 'Profil';
      default:
        return 'Dashboard';
    }
  }

  bool get _isOnDashboardHome =>
      _currentIndex == 0 && _subPage == _DashboardSubPage.none;

  Widget _buildActiveBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardTab();
      case 1:
        return KelasScreen(
          key: ValueKey(
            'kelas_${_targetCourseCode}_$_openKelasHistoryDirectly',
          ),
          controller: c,
          initialCourseCode: _targetCourseCode,
          openHistoryDirectly: _openKelasHistoryDirectly,
          onOpenMateriTab: () => _selectMainTab(2),
        );
      case 2:
        return MateriScreen(
          key: ValueKey(
            'materi_${_targetCourseCode}_${_targetChapterNumber}_$_openMateriAssignmentsTab',
          ),
          controller: c,
          openAssignmentsDirectly: _openMateriAssignmentsTab,
          initialCourseCode: _targetCourseCode,
          initialChapterNumber: _targetChapterNumber,
        );
      case 3:
        return DiscussionScreen(controller: c);
      case 4:
        return ProfileScreen(
          controller: c,
          onOpenKelas: () => _selectMainTab(1),
          onOpenMateri: () => _selectMainTab(2, openAssignmentsTab: false),
          onOpenTugas: () => _selectMainTab(2, openAssignmentsTab: true),
          onOpenManualBook: () {
            setState(() {
              _currentIndex = 0;
              _subPage = _DashboardSubPage.manualBook;
            });
          },
          onToggleLanguage: _handleToggleLanguage,
          onToggleDarkMode: _handleToggleDarkMode,
          isDarkMode:
              Theme.of(context).brightness == Brightness.dark ||
              _localDarkOverride,
          onLogout: _handleLogout,
        );
      default:
        return _buildDashboardTab();
    }
  }

  Widget _buildDashboardTab() {
    switch (_subPage) {
      case _DashboardSubPage.xpDetail:
        return XpDetailScreen(
          controller: c,
          xp: _xp,
          level: _level,
          xpToNextLevel: _xpToNextLevel,
          levelProgress: _levelProgress,
          onBack: () => setState(() => _subPage = _DashboardSubPage.none),
        );
      case _DashboardSubPage.notifications:
        return NotificationsScreen(
          controller: c,
          onBack: () => setState(() => _subPage = _DashboardSubPage.none),
          onOpenPretest: () => setState(() {
            _openQuizResultDirectly = false;
            _targetCourseCode = null;
            _targetChapterNumber = null;
            _subPage = _DashboardSubPage.pretest;
          }),
          onOpenDiscussionTab: () => _selectMainTab(3),
        );
      case _DashboardSubPage.pretest:
        return QuizSelectionScreen(
          key: ValueKey(
            'pre_${_targetCourseCode}_${_targetChapterNumber}_$_openQuizResultDirectly',
          ),
          controller: c,
          isPosttest: false,
          initialCourseCode: _targetCourseCode,
          initialChapterNumber: _targetChapterNumber,
          openResultDirectly: _openQuizResultDirectly,
          onBack: () => setState(() {
            _subPage = _DashboardSubPage.none;
            _openQuizResultDirectly = false;
          }),
        );
      case _DashboardSubPage.video:
        return VideoLearningScreen(
          controller: c,
          onBack: () => setState(() => _subPage = _DashboardSubPage.none),
        );
      case _DashboardSubPage.posttest:
        return QuizSelectionScreen(
          key: ValueKey(
            'post_${_targetCourseCode}_${_targetChapterNumber}_$_openQuizResultDirectly',
          ),
          controller: c,
          isPosttest: true,
          initialCourseCode: _targetCourseCode,
          initialChapterNumber: _targetChapterNumber,
          openResultDirectly: _openQuizResultDirectly,
          onBack: () => setState(() {
            _subPage = _DashboardSubPage.none;
            _openQuizResultDirectly = false;
          }),
        );
      case _DashboardSubPage.manualBook:
        return ManualBookScreen(
          controller: c,
          onBack: () => setState(() => _subPage = _DashboardSubPage.none),
        );
      case _DashboardSubPage.none:
        break;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: DashboardView(
            controller: c,
            onOpenXpModal: () =>
                setState(() => _subPage = _DashboardSubPage.xpDetail),
            onNavigateTab: (tabIndex, {bool openSchedule = false}) {
              if (openSchedule) {
                _selectMainTab(1);
              } else {
                _selectMainTab(tabIndex.clamp(0, 4));
              }
            },
            onOpenQuiz: (mode) {
              setState(() {
                _openQuizResultDirectly = false;
                _targetCourseCode = null;
                _targetChapterNumber = null;
                _subPage = mode == 'posttest'
                    ? _DashboardSubPage.posttest
                    : _DashboardSubPage.pretest;
              });
            },
            onOpenVideo: () =>
                setState(() => _subPage = _DashboardSubPage.video),
            onOpenManual: () =>
                setState(() => _subPage = _DashboardSubPage.manualBook),
            onOpenHistoryItem: _routeFromHistoryItem,
            onOpenAllHistory: () =>
                setState(() => _subPage = _DashboardSubPage.xpDetail),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        // Jika user memiliki peran Admin, langsung tampilkan Admin Console
        if (c.currentUser?.role == AppRole.admin) {
          return AdminDashboardScreen(controller: c, onLogout: _handleLogout);
        }

        final isEn = c.isEnglish;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isDesktop = MediaQuery.of(context).size.width >= 860;

        final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
        final borderColor = isDark
            ? AppColors.darkBorder
            : const Color(0xFFE2E8F0);
        final titleColor = isDark
            ? AppColors.darkTextPrimary
            : const Color(0xFF0F172A);
        final subColor = isDark
            ? AppColors.darkTextSecondary
            : const Color(0xFF64748B);

        final userName = c.currentUser?.name ?? 'Alimiana';
        final roleDisplay =
            c.currentUser?.roleLabel(isEnglish: isEn) ??
            (isEn ? 'Student' : 'Mahasiswa');
        final initials = userName.trim().length >= 2
            ? userName.trim().substring(0, 2).toUpperCase()
            : 'AL';

        final navItems = [
          _NavMenuItem(
            index: 0,
            icon: Icons.grid_view_rounded,
            label: 'Dashboard',
          ),
          _NavMenuItem(
            index: 1,
            icon: Icons.school_outlined,
            label: isEn ? 'Classes' : 'Kelas',
          ),
          _NavMenuItem(
            index: 2,
            icon: Icons.menu_book_outlined,
            label: isEn ? 'Materials' : 'Materi',
          ),
          _NavMenuItem(
            index: 3,
            icon: Icons.chat_bubble_outline_rounded,
            label: isEn ? 'Discussion' : 'Diskusi',
          ),
          _NavMenuItem(
            index: 4,
            icon: Icons.person_outline_rounded,
            label: isEn ? 'Profile' : 'Profil',
          ),
        ];

        if (!isDesktop) {
          return Scaffold(
            backgroundColor: isDark
                ? AppColors.darkBgCanvas
                : AppColors.bgCanvas,
            appBar: AppBar(
              backgroundColor: surfaceColor,
              elevation: 0,
              scrolledUnderElevation: 0,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: borderColor),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _activeSectionTitle(isEn),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    'Pendidikan Teknologi Informasi',
                    style: GoogleFonts.dmSans(fontSize: 11, color: subColor),
                  ),
                ],
              ),
              actions: [
                if (_isOnDashboardHome)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Material(
                      color: surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: borderColor),
                      ),
                      child: InkWell(
                        onTap: () => setState(
                          () => _subPage = _DashboardSubPage.notifications,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(
                            Icons.notifications_none_rounded,
                            size: 19,
                            color: titleColor,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            body: _buildActiveBody(),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: _selectMainTab,
              backgroundColor: surfaceColor,
              indicatorColor: isDark
                  ? AppColors.primary.withValues(alpha: 0.28)
                  : const Color(0xFFE6F7F2),
              destinations: navItems
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item.icon, color: subColor),
                      selectedIcon: Icon(
                        item.icon,
                        color: isDark
                            ? AppColors.darkPrimary
                            : AppColors.primary,
                      ),
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
          );
        }

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
          body: Row(
            children: [
              // Sidebar Kiri
              Container(
                width: 224,
                decoration: BoxDecoration(
                  color: surfaceColor,
                  border: Border(right: BorderSide(color: borderColor)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      child: _currentIndex == 0
                          ? Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'T',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Techify',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              _activeSectionTitle(isEn),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: navItems.map((item) {
                          final isActive = _currentIndex == item.index;
                          final activeBg = isDark
                              ? AppColors.primary.withValues(alpha: 0.24)
                              : const Color(0xFFE6F7F2);
                          final activeBorder = isDark
                              ? AppColors.primary.withValues(alpha: 0.45)
                              : const Color(0xFFCCFBF1);
                          final activeContentColor = isDark
                              ? const Color(0xFF5EEAD4)
                              : const Color(0xFF0E7A5F);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Material(
                              color: isActive ? activeBg : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: isActive
                                      ? activeBorder
                                      : Colors.transparent,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => _selectMainTab(item.index),
                                hoverColor: isDark
                                    ? AppColors.primary.withValues(alpha: 0.14)
                                    : const Color(0xFFF0FDFA),
                                splashColor: isDark
                                    ? AppColors.primary.withValues(alpha: 0.24)
                                    : const Color(0xFFCCFBF1),
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: 18,
                                        color: isActive
                                            ? activeContentColor
                                            : subColor,
                                      ),
                                      const SizedBox(width: 11),
                                      Text(
                                        item.label,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13.5,
                                          fontWeight: isActive
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isActive
                                              ? activeContentColor
                                              : subColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const Spacer(),

                    Divider(height: 1, color: borderColor),

                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Material(
                            color: surfaceColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: borderColor),
                            ),
                            child: InkWell(
                              onTap: _handleToggleLanguage,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.language_rounded,
                                      size: 16,
                                      color: subColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        isEn ? 'Language' : 'Bahasa',
                                        style: GoogleFonts.dmSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: titleColor,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      isEn ? 'EN' : 'ID',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => _selectMainTab(4),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 6,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        initials,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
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
                                          userName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: titleColor,
                                          ),
                                        ),
                                        Text(
                                          '$roleDisplay · Lv.$_level',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 11,
                                            color: subColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Konten Utama Kanan
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 54,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        border: Border(bottom: BorderSide(color: borderColor)),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 940),
                          child: Row(
                            children: [
                              Text(
                                'Pendidikan Teknologi Informasi',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: subColor,
                                ),
                              ),
                              const Spacer(),
                              if (_isOnDashboardHome)
                                Material(
                                  color: surfaceColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(color: borderColor),
                                  ),
                                  child: InkWell(
                                    onTap: () => setState(
                                      () => _subPage =
                                          _DashboardSubPage.notifications,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 36,
                                      height: 36,
                                      child: Icon(
                                        Icons.notifications_none_rounded,
                                        size: 18,
                                        color: titleColor,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: _buildActiveBody()),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavMenuItem {
  final int index;
  final IconData icon;
  final String label;

  const _NavMenuItem({
    required this.index,
    required this.icon,
    required this.label,
  });
}
