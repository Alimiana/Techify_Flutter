import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_overview_section.dart';
import '../../widgets/techfiy_skeleton.dart';
import 'admin_course_form_page.dart';
import 'admin_moderation_pages.dart';
import 'admin_user_pages.dart';

typedef JsonMap = Map<String, dynamic>;
typedef JsonQuerySnapshot = QuerySnapshot<JsonMap>;

class AdminDashboardScreen extends StatefulWidget {
  final TechfiyController controller;
  final VoidCallback? onLogout;

  const AdminDashboardScreen({
    super.key,
    required this.controller,
    this.onLogout,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 0: Ringkasan, 1: Pengguna & Role, 2: Mata Kuliah, 3: Moderasi & Info
  int _selectedTabIndex = 0;
  int _userSubTab = 0; // 0: Daftar Akun, 1: Whitelist NIM
  String _roleFilter = 'Semua';
  String _searchQuery = '';

  TechfiyController get c => widget.controller;

  Future<void> _updateUserRole(String docId, String newRole) async {
    try {
      await _db.collection('users').doc(docId).update({
        'role': newRole,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            c.t(
              'Peran pengguna diperbarui menjadi ${newRole.toUpperCase()}',
              'User role updated to ${newRole.toUpperCase()}',
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Gagal mengubah role: $e'),
        ),
      );
    }
  }

  Future<void> _toggleUserActiveStatus(String docId, bool nextStatus) async {
    try {
      await _db.collection('users').doc(docId).update({
        'isActive': nextStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: nextStatus ? AppColors.primary : Colors.orange,
          content: Text(
            nextStatus
                ? c.t('Akun diaktifkan kembali', 'Account reactivated')
                : c.t('Akun dinonaktifkan sementara', 'Account suspended'),
          ),
        ),
      );
    } catch (_) {}
  }

  Future<void> _openAddUserPage() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminAddUserPage(controller: c, db: _db),
      ),
    );
  }

  Future<void> _openEditUserPage(String docId, JsonMap userData) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminEditUserPage(
          controller: c,
          db: _db,
          docId: docId,
          userData: userData,
        ),
      ),
    );
  }

  Future<void> _openAddNimPage() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => AdminAddNimPage(controller: c)),
    );
  }

  Future<void> _openCourseFormPage({
    String? docId,
    JsonMap? existingData,
  }) async {
    final dosenSnap = await _db
        .collection('users')
        .where('role', isEqualTo: 'dosen')
        .get();
    final dosenList = dosenSnap.docs.map((d) {
      final data = d.data();
      return {
        'email': (data['email'] ?? d.id).toString(),
        'name': (data['name'] ?? d.id).toString(),
      };
    }).toList();

    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminCourseFormPage(
          controller: c,
          db: _db,
          docId: docId,
          existingData: existingData,
          dosenList: dosenList,
        ),
      ),
    );
  }

  Future<void> _openAnnouncementFormPage({
    String? docId,
    JsonMap? existingData,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminAnnouncementFormPage(
          controller: c,
          db: _db,
          docId: docId,
          existingData: existingData,
        ),
      ),
    );
  }

  Future<void> _openDiscussionDetailPage({
    required String docId,
    required JsonMap data,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminDiscussionDetailPage(
          controller: c,
          db: _db,
          docId: docId,
          data: data,
        ),
      ),
    );
  }

  String _sectionTitle(bool isEn) {
    switch (_selectedTabIndex) {
      case 0:
        return isEn ? 'System Overview' : 'Ringkasan Sistem';
      case 1:
        return isEn ? 'Users & Roles' : 'Pengguna & Role';
      case 2:
        return isEn ? 'Courses' : 'Mata Kuliah';
      case 3:
        return isEn ? 'Moderation & Info' : 'Moderasi & Info';
      default:
        return 'Admin Console';
    }
  }

  Widget _buildActiveModule({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    switch (_selectedTabIndex) {
      case 0:
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 28,
            22,
            isMobile ? 16 : 28,
            40,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: AdminOverviewSection(
                controller: c,
                db: _db,
                onNavigateTab: (index) => setState(() {
                  _selectedTabIndex = index;
                  if (index == 1) {
                    _userSubTab = 0;
                    _roleFilter = 'Semua';
                  }
                }),
                onNavigateUsersWithRole: (roleFilter) => setState(() {
                  _selectedTabIndex = 1;
                  _userSubTab = 0;
                  _roleFilter = roleFilter;
                }),
                onQuickAddUser: _openAddUserPage,
                onQuickAddCourse: () => _openCourseFormPage(),
                onQuickAddAnnouncement: () => _openAnnouncementFormPage(),
              ),
            ),
          ),
        );
      case 1:
        return _buildUsersTab(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
      case 2:
        return _buildCoursesTab(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
      case 3:
        return _buildModerationAndInfoTab(
          isEn: isEn,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget? _buildFloatingAction(bool isEn) {
    if (_selectedTabIndex == 1) {
      return FloatingActionButton.extended(
        onPressed: _userSubTab == 0 ? _openAddUserPage : _openAddNimPage,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _userSubTab == 0
              ? (isEn ? 'Add Account' : 'Tambah Akun')
              : (isEn ? 'Add NIM' : 'Tambah NIM'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      );
    }
    if (_selectedTabIndex == 2) {
      return FloatingActionButton.extended(
        onPressed: () => _openCourseFormPage(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          isEn ? 'Add Course' : 'Tambah Mata Kuliah',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      );
    }
    if (_selectedTabIndex == 3) {
      return FloatingActionButton.extended(
        onPressed: () => _openAnnouncementFormPage(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.campaign_rounded),
        label: Text(
          isEn ? 'New Announcement' : 'Buat Pengumuman',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isEn = c.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = MediaQuery.of(context).size.width >= 860;
    final isMobile = MediaQuery.of(context).size.width < 680;

    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    final adminName = c.currentUser?.name ?? 'Admin Prodi';
    final adminIdentity = c.currentUser?.identityNumber.isNotEmpty == true
        ? c.currentUser!.identityNumber
        : 'Administrator';
    final initials = adminName.trim().length >= 2
        ? adminName.trim().substring(0, 2).toUpperCase()
        : 'AD';

    final navItems = [
      _AdminNavItem(
        index: 0,
        icon: Icons.dashboard_rounded,
        label: isEn ? 'Overview' : 'Ringkasan',
      ),
      _AdminNavItem(
        index: 1,
        icon: Icons.manage_accounts_rounded,
        label: isEn ? 'Users & Roles' : 'Pengguna & Role',
      ),
      _AdminNavItem(
        index: 2,
        icon: Icons.menu_book_rounded,
        label: isEn ? 'Courses' : 'Mata Kuliah',
      ),
      _AdminNavItem(
        index: 3,
        icon: Icons.campaign_rounded,
        label: isEn ? 'Moderation' : 'Moderasi & Info',
      ),
    ];

    if (!isDesktop) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
        appBar: AppBar(
          backgroundColor: surfaceColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: borderColor),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'ADMIN',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _sectionTitle(isEn),
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: c.toggleTheme,
              tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
                size: 20,
                color: subColor,
              ),
            ),
            if (widget.onLogout != null)
              IconButton(
                onPressed: widget.onLogout,
                tooltip: isEn ? 'Logout' : 'Keluar',
                icon: Icon(Icons.logout_rounded, size: 20, color: subColor),
              ),
          ],
        ),
        floatingActionButton: _buildFloatingAction(isEn),
        body: _buildActiveModule(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedTabIndex,
          onDestinationSelected: (i) => setState(() => _selectedTabIndex = i),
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
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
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
      floatingActionButton: _buildFloatingAction(isEn),
      body: Row(
        children: [
          Container(
            width: 232,
            decoration: BoxDecoration(
              color: surfaceColor,
              border: Border(right: BorderSide(color: borderColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Row(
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
                      const SizedBox(width: 9),
                      Text(
                        'Techify',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.primary.withValues(alpha: 0.24)
                              : const Color(0xFFE6F7F2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'ADMIN',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? const Color(0xFF5EEAD4)
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: navItems.map((item) {
                      final isActive = _selectedTabIndex == item.index;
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
                            onTap: () =>
                                setState(() => _selectedTabIndex = item.index),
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
                      Row(
                        children: [
                          Expanded(
                            child: Material(
                              color: surfaceColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: borderColor),
                              ),
                              child: InkWell(
                                onTap: c.toggleLanguage,
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.language_rounded,
                                        size: 15,
                                        color: subColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        isEn ? 'EN' : 'ID',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: surfaceColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: borderColor),
                            ),
                            child: InkWell(
                              onTap: c.toggleTheme,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Icon(
                                  isDark
                                      ? Icons.light_mode_rounded
                                      : Icons.dark_mode_outlined,
                                  size: 17,
                                  color: subColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  adminName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                                Text(
                                  adminIdentity,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    color: subColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.onLogout != null)
                            IconButton(
                              onPressed: widget.onLogout,
                              tooltip: isEn ? 'Logout' : 'Keluar',
                              icon: Icon(
                                Icons.logout_rounded,
                                size: 18,
                                color: subColor,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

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
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Row(
                        children: [
                          Text(
                            isEn ? 'IT Education · Administrator Console' : 'Pendidikan Teknologi Informasi · Panel Administrator',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: subColor,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => _openAnnouncementFormPage(),
                            icon: const Icon(Icons.campaign_outlined, size: 17),
                            label: Text(
                              isEn ? 'Broadcast Info' : 'Kirim Pengumuman',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _buildActiveModule(
                    isEn: isEn,
                    isDark: isDark,
                    isMobile: isMobile,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    titleColor: titleColor,
                    subColor: subColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // MODUL 2: PENGGUNA, ROLE & WHITELIST NIM
  // ===========================================================================
  Widget _buildUsersTab({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 28,
            16,
            isMobile ? 16 : 28,
            4,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SubModeChip(
                        label: isEn
                            ? 'User Accounts & Roles'
                            : 'Daftar Akun & Role',
                        active: _userSubTab == 0,
                        onTap: () => setState(() => _userSubTab = 0),
                      ),
                    ),
                    Expanded(
                      child: _SubModeChip(
                        label: isEn
                            ? 'Student NIM Whitelist'
                            : 'Whitelist NIM Mahasiswa',
                        active: _userSubTab == 1,
                        onTap: () => setState(() => _userSubTab = 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: _userSubTab == 0
              ? _buildUserAccountsList(
                  isEn: isEn,
                  isDark: isDark,
                  isMobile: isMobile,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  titleColor: titleColor,
                  subColor: subColor,
                )
              : _buildNimWhitelistList(
                  isEn: isEn,
                  isDark: isDark,
                  isMobile: isMobile,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  titleColor: titleColor,
                  subColor: subColor,
                ),
        ),
      ],
    );
  }

  Widget _buildUserAccountsList({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return StreamBuilder<JsonQuerySnapshot>(
      stream: _db.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const TechfiyListSkeleton(
            showSearchBar: true,
            showFilterChips: true,
          );
        }

        final docs = snapshot.data?.docs ?? [];
        final filtered = docs.where((doc) {
          final d = doc.data();
          final role = (d['role'] ?? 'mahasiswa').toString();
          final name = (d['name'] ?? '').toString().toLowerCase();
          final email = (d['email'] ?? doc.id).toString().toLowerCase();

          final matchesRole =
              _roleFilter == 'Semua' || role == _roleFilter.toLowerCase();
          final matchesSearch =
              _searchQuery.isEmpty ||
              name.contains(_searchQuery) ||
              email.contains(_searchQuery);
          return matchesRole && matchesSearch;
        }).toList();

        return ListView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 28,
            12,
            isMobile ? 16 : 28,
            96,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      onChanged: (v) =>
                          setState(() => _searchQuery = v.trim().toLowerCase()),
                      style: GoogleFonts.dmSans(
                        fontSize: 13.5,
                        color: titleColor,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded, color: subColor),
                        hintText: isEn
                            ? 'Search by name or email...'
                            : 'Cari nama atau email pengguna...',
                        hintStyle: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: subColor,
                        ),
                        filled: true,
                        fillColor: surfaceColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: borderColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['Semua', 'Mahasiswa', 'Dosen', 'Admin'].map((
                          r,
                        ) {
                          final active = _roleFilter == r;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              selected: active,
                              selectedColor: AppColors.primary.withValues(
                                alpha: 0.18,
                              ),
                              checkmarkColor: AppColors.primary,
                              backgroundColor: surfaceColor,
                              side: BorderSide(
                                color: active ? AppColors.primary : borderColor,
                              ),
                              label: Text(
                                r,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: active ? AppColors.primary : subColor,
                                ),
                              ),
                              onSelected: (_) =>
                                  setState(() => _roleFilter = r),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            isEn
                                ? 'No matching users found.'
                                : 'Belum ada data pengguna yang cocok.',
                            style: GoogleFonts.dmSans(
                              fontSize: 13.5,
                              color: subColor,
                            ),
                          ),
                        ),
                      )
                    else
                      ...filtered.map((doc) {
                        final d = doc.data();
                        final name = (d['name'] ?? 'Pengguna').toString();
                        final email = (d['email'] ?? doc.id).toString();
                        final role = (d['role'] ?? 'mahasiswa').toString();
                        final isActive = d['isActive'] != false;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: surfaceColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: borderColor),
                            ),
                            child: InkWell(
                              onTap: () => _openEditUserPage(doc.id, d),
                              borderRadius: BorderRadius.circular(14),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: !isActive
                                          ? Colors.grey
                                          : (role == 'admin'
                                                ? const Color(0xFF7C3AED)
                                                : (role == 'dosen'
                                                      ? AppColors.primary
                                                      : const Color(
                                                          0xFF0284C7,
                                                        ))),
                                      child: Text(
                                        name.isNotEmpty
                                            ? name[0].toUpperCase()
                                            : 'U',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  name,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: titleColor,
                                                      ),
                                                ),
                                              ),
                                              if (!isActive) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.red
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    'NONAKTIF',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          fontSize: 9.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: Colors
                                                              .red
                                                              .shade400,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          Text(
                                            email,
                                            style: GoogleFonts.dmSans(
                                              fontSize: 12,
                                              color: subColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    DropdownButton<String>(
                                      value:
                                          [
                                            'mahasiswa',
                                            'dosen',
                                            'admin',
                                          ].contains(role)
                                          ? role
                                          : 'mahasiswa',
                                      underline: const SizedBox.shrink(),
                                      dropdownColor: isDark
                                          ? AppColors.darkSurfaceElevated
                                          : Colors.white,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'mahasiswa',
                                          child: Text('Mahasiswa'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'dosen',
                                          child: Text('Dosen'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'admin',
                                          child: Text('Admin'),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null && val != role) {
                                          _updateUserRole(doc.id, val);
                                        }
                                      },
                                    ),
                                    IconButton(
                                      tooltip: isActive
                                          ? 'Nonaktifkan Akun'
                                          : 'Aktifkan Akun',
                                      onPressed: () => _toggleUserActiveStatus(
                                        doc.id,
                                        !isActive,
                                      ),
                                      icon: Icon(
                                        isActive
                                            ? Icons.block_rounded
                                            : Icons
                                                  .check_circle_outline_rounded,
                                        size: 18,
                                        color: isActive
                                            ? subColor
                                            : const Color(0xFF10B981),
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
          ],
        );
      },
    );
  }

  Widget _buildNimWhitelistList({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return StreamBuilder<JsonQuerySnapshot>(
      stream: c.streamAllowedNims(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const TechfiyListSkeleton(showBanner: true);
        }

        final docs = snapshot.data?.docs ?? [];
        return ListView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 28,
            12,
            isMobile ? 16 : 28,
            96,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.primary.withValues(alpha: 0.14)
                            : const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? AppColors.primary.withValues(alpha: 0.35)
                              : const Color(0xFF99F6E4),
                        ),
                      ),
                      child: Text(
                        isEn
                            ? 'When at least one NIM is listed here, only students with a registered NIM can create an account.'
                            : 'Jika daftar NIM ini berisi data, hanya mahasiswa dengan NIM terdaftar yang dapat menyelesaikan pendaftaran akun.',
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          color: isDark
                              ? const Color(0xFF99F6E4)
                              : const Color(0xFF0F766E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (docs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            isEn
                                ? 'No NIM whitelist entries yet. Tap "+ Add NIM" below.'
                                : 'Belum ada NIM di whitelist. Tekan "+ Tambah NIM" di kanan bawah.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmSans(
                              fontSize: 13.5,
                              color: subColor,
                            ),
                          ),
                        ),
                      )
                    else
                      ...docs.map((doc) {
                        final d = doc.data();
                        final nim = (d['nim'] ?? doc.id).toString();
                        final name = (d['name'] ?? '').toString();
                        final isClaimed = d['isClaimed'] == true;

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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  nim,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name.isNotEmpty
                                          ? name
                                          : (isEn
                                                ? 'Registered Student'
                                                : 'Mahasiswa Terdaftar'),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                    Text(
                                      isClaimed
                                          ? (isEn
                                                ? 'Account claimed'
                                                : 'Sudah diklaim mahasiswa')
                                          : (isEn
                                                ? 'Waiting for registration'
                                                : 'Menunggu pendaftaran'),
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        color: isClaimed
                                            ? const Color(0xFF10B981)
                                            : subColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => c.removeAllowedNim(nim),
                                tooltip: isEn ? 'Delete NIM' : 'Hapus NIM',
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.red.shade400,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // MODUL 3: MANAJEMEN MATA KULIAH
  // ===========================================================================
  Widget _buildCoursesTab({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return StreamBuilder<JsonQuerySnapshot>(
      stream: _db
          .collection('courses')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const TechfiyListSkeleton(itemCount: 4);
        }

        final courses = snapshot.data?.docs ?? [];
        if (courses.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                isEn
                    ? 'No courses yet.\nTap "+ Add Course" on the bottom right.'
                    : 'Belum ada mata kuliah.\nTekan tombol "+ Tambah Mata Kuliah" di kanan bawah.',
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(fontSize: 13.5, color: subColor),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 28,
            18,
            isMobile ? 16 : 28,
            96,
          ),
          itemCount: courses.length,
          itemBuilder: (context, idx) {
            final doc = courses[idx];
            final d = doc.data();
            final code = (d['code'] ?? 'MK').toString();
            final title = (d['title'] ?? 'Mata Kuliah').toString();
            final sks = (d['sks'] ?? 3).toString();
            final semester = (d['semester'] ?? 3).toString();
            final lecturerName = (d['lecturerName'] ?? 'Belum ditentukan')
                .toString();

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: borderColor),
                    ),
                    child: InkWell(
                      onTap: () =>
                          _openCourseFormPage(docId: doc.id, existingData: d),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.primary.withValues(alpha: 0.18)
                                    : AppColors.tealBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                code,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Dosen: $lecturerName · $sks SKS · Semester $semester',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12.5,
                                      color: subColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: isEn
                                  ? 'Edit Course'
                                  : 'Edit Mata Kuliah',
                              onPressed: () => _openCourseFormPage(
                                docId: doc.id,
                                existingData: d,
                              ),
                              icon: Icon(Icons.edit_outlined, color: subColor),
                            ),
                            IconButton(
                              tooltip: isEn
                                  ? 'Delete Course'
                                  : 'Hapus Mata Kuliah',
                              onPressed: () => _db
                                  .collection('courses')
                                  .doc(doc.id)
                                  .delete(),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red.shade400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // MODUL 4: MODERASI DISKUSI & PENGUMUMAN GLOBAL
  // ===========================================================================
  Widget _buildModerationAndInfoTab({
    required bool isEn,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        22,
        isMobile ? 16 : 28,
        96,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.campaign_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn
                                  ? 'Academic Announcements'
                                  : 'Pengumuman Akademik Prodi',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isEn
                                  ? 'Publish schedules, exam notices, and updates to Students & Lecturers.'
                                  : 'Kirim info jadwal kuliah, ujian, atau pembaruan ke Mahasiswa & Dosen.',
                              style: GoogleFonts.dmSans(
                                fontSize: 12.5,
                                color: subColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () => _openAnnouncementFormPage(),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        label: Text(
                          isEn ? 'Create' : 'Buat Info',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                Text(
                  isEn
                      ? 'Published Announcements'
                      : 'Riwayat Pengumuman Terkirim',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 10),
                StreamBuilder<JsonQuerySnapshot>(
                  stream: _db
                      .collection('announcements')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, annSnap) {
                    if (annSnap.connectionState == ConnectionState.waiting &&
                        !annSnap.hasData) {
                      return const TechfiyListSkeleton(
                        itemCount: 2,
                        padding: EdgeInsets.zero,
                      );
                    }

                    final announcements = annSnap.data?.docs ?? [];
                    if (announcements.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          isEn
                              ? 'No announcements published yet.'
                              : 'Belum ada pengumuman yang dikirim.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: subColor,
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: announcements.map((doc) {
                        final d = doc.data();
                        final title = (d['title'] ?? 'Pengumuman').toString();
                        final body = (d['body'] ?? '').toString();
                        final target = (d['targetRole'] ?? 'all').toString();
                        final targetLabel = target == 'mahasiswa'
                            ? 'Mahasiswa'
                            : (target == 'dosen' ? 'Dosen' : 'Semua Pengguna');

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: surfaceColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: borderColor),
                            ),
                            child: InkWell(
                              onTap: () => _openAnnouncementFormPage(
                                docId: doc.id,
                                existingData: d,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              targetLabel,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.primary,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            title,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: titleColor,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            body,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.dmSans(
                                              fontSize: 12.5,
                                              color: subColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: isEn
                                          ? 'Edit Announcement'
                                          : 'Edit Pengumuman',
                                      onPressed: () =>
                                          _openAnnouncementFormPage(
                                            docId: doc.id,
                                            existingData: d,
                                          ),
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        color: subColor,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: isEn
                                          ? 'Delete Announcement'
                                          : 'Hapus Pengumuman',
                                      onPressed: () => _db
                                          .collection('announcements')
                                          .doc(doc.id)
                                          .delete(),
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: Colors.red.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 22),
                Text(
                  isEn
                      ? 'Discussion Forum Moderation'
                      : 'Moderasi Topik Diskusi Kelas',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 10),
                StreamBuilder<JsonQuerySnapshot>(
                  stream: _db
                      .collection('discussions')
                      .orderBy('updatedAt', descending: true)
                      .snapshots(),
                  builder: (context, discSnap) {
                    if (discSnap.connectionState == ConnectionState.waiting &&
                        !discSnap.hasData) {
                      return const TechfiyListSkeleton(
                        itemCount: 2,
                        padding: EdgeInsets.zero,
                      );
                    }

                    final threads = discSnap.data?.docs ?? [];
                    if (threads.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          isEn
                              ? 'No discussion threads in Firestore yet.'
                              : 'Belum ada topik diskusi di Firestore.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: subColor,
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: threads.map((doc) {
                        final d = doc.data();
                        final title = (d['title'] ?? 'Topik Diskusi')
                            .toString();
                        final courseTag = (d['courseTag'] ?? 'Umum').toString();
                        final author = (d['authorName'] ?? 'Pengguna')
                            .toString();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: surfaceColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: borderColor),
                            ),
                            child: InkWell(
                              onTap: () => _openDiscussionDetailPage(
                                docId: doc.id,
                                data: d,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            courseTag,
                                            style: GoogleFonts.dmSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            title,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: titleColor,
                                            ),
                                          ),
                                          Text(
                                            'Oleh: $author',
                                            style: GoogleFonts.dmSans(
                                              fontSize: 12,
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
                                    IconButton(
                                      tooltip: isEn
                                          ? 'Remove Thread'
                                          : 'Hapus Topik Diskusi',
                                      onPressed: () => _db
                                          .collection('discussions')
                                          .doc(doc.id)
                                          .delete(),
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: Colors.red.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminNavItem {
  final int index;
  final IconData icon;
  final String label;

  const _AdminNavItem({
    required this.index,
    required this.icon,
    required this.label,
  });
}

class _SubModeChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SubModeChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}
