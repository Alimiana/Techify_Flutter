import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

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
  int _selectedTabIndex = 0; // 0: Ringkasan, 1: Pengguna & Role, 2: Mata Kuliah
  String _roleFilter = 'Semua';
  String _searchQuery = '';

  Future<void> _updateUserRole(String emailDocId, String newRole) async {
    try {
      await _db.collection('users').doc(emailDocId).update({
        'role': newRole,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text('Role $emailDocId diubah menjadi ${newRole.toUpperCase()}'),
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

  Future<void> _openAddUserModal() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String selectedRole = 'dosen';
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final titleColor = isDark
                ? AppColors.darkTextPrimary
                : const Color(0xFF0F172A);
            final subColor = isDark
                ? AppColors.darkTextSecondary
                : const Color(0xFF64748B);
            final borderColor = isDark
                ? AppColors.darkBorder
                : const Color(0xFFE2E8F0);
            final fillBg = isDark
                ? AppColors.darkSurfaceElevated
                : const Color(0xFFF8FAFC);

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Daftarkan Akun & Role Baru',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: Icon(Icons.close_rounded, color: subColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nama Lengkap',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Dr. Andi Saputra, M.Kom.',
                      hintStyle: GoogleFonts.dmSans(fontSize: 13, color: subColor),
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Alamat Email Login',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Contoh: andi.dosen@techify.ac.id',
                      hintStyle: GoogleFonts.dmSans(fontSize: 13, color: subColor),
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Hak Akses (Role)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    dropdownColor: isDark
                        ? AppColors.darkSurfaceElevated
                        : Colors.white,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'dosen', child: Text('Dosen')),
                      DropdownMenuItem(
                        value: 'mahasiswa',
                        child: Text('Mahasiswa'),
                      ),
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedRole = v);
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final name = nameCtrl.text.trim();
                              final email = emailCtrl.text.trim().toLowerCase();
                              if (name.isEmpty || email.isEmpty) return;

                              setModalState(() => isSaving = true);
                              try {
                                await _db.collection('users').doc(email).set({
                                  'name': name,
                                  'email': email,
                                  'role': selectedRole,
                                  'isActive': true,
                                  'createdAt': FieldValue.serverTimestamp(),
                                }, SetOptions(merge: true));

                                if (ctx.mounted) Navigator.pop(ctx);
                              } catch (e) {
                                setModalState(() => isSaving = false);
                              }
                            },
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      label: Text(
                        isSaving ? 'Menyimpan...' : 'Simpan Akun Pengguna',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openCourseFormModal({
    String? docId,
    Map<String, dynamic>? existingData,
    required List> dosenList,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final codeCtrl = TextEditingController(
      text: existingData?['code']?.toString() ?? '',
    );
    final nameCtrl = TextEditingController(
      text: existingData?['title']?.toString() ?? '',
    );
    final sksCtrl = TextEditingController(
      text: (existingData?['sks'] ?? 3).toString(),
    );

    String selectedDosenEmail =
        existingData?['lecturerEmail']?.toString() ??
        (dosenList.isNotEmpty ? dosenList.first['email']! : '');
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final titleColor = isDark
                ? AppColors.darkTextPrimary
                : const Color(0xFF0F172A);
            final subColor = isDark
                ? AppColors.darkTextSecondary
                : const Color(0xFF64748B);
            final borderColor = isDark
                ? AppColors.darkBorder
                : const Color(0xFFE2E8F0);
            final fillBg = isDark
                ? AppColors.darkSurfaceElevated
                : const Color(0xFFF8FAFC);

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        docId == null
                            ? 'Tambah Mata Kuliah Baru'
                            : 'Edit Mata Kuliah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: Icon(Icons.close_rounded, color: subColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kode MK',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: codeCtrl,
                              style: GoogleFonts.dmSans(
                                fontSize: 13.5,
                                color: titleColor,
                              ),
                              decoration: InputDecoration(
                                hintText: 'IF301',
                                hintStyle: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  color: subColor,
                                ),
                                filled: true,
                                fillColor: fillBg,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SKS',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: sksCtrl,
                              keyboardType: TextInputType.number,
                              style: GoogleFonts.dmSans(
                                fontSize: 13.5,
                                color: titleColor,
                              ),
                              decoration: InputDecoration(
                                hintText: '3',
                                filled: true,
                                fillColor: fillBg,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nama Mata Kuliah',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Pemrograman Berorientasi Objek',
                      hintStyle: GoogleFonts.dmSans(fontSize: 13, color: subColor),
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Dosen Pengampu',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (dosenList.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Belum ada user ber-role Dosen. Ubah role user menjadi Dosen terlebih dahulu di tab Pengguna.',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: titleColor,
                        ),
                      ),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: dosenList.any(
                              (d) => d['email'] == selectedDosenEmail,
                            )
                          ? selectedDosenEmail
                          : dosenList.first['email'],
                      dropdownColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : Colors.white,
                      style: GoogleFonts.dmSans(
                        fontSize: 13.5,
                        color: titleColor,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: fillBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: borderColor),
                        ),
                      ),
                      items: dosenList
                          .map(
                            (d) => DropdownMenuItem(
                              value: d['email'],
                              child: Text('${d['name']} (${d['email']})'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setModalState(() => selectedDosenEmail = v);
                        }
                      },
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final code = codeCtrl.text.trim().toUpperCase();
                              final title = nameCtrl.text.trim();
                              final sks = int.tryParse(sksCtrl.text.trim()) ?? 3;
                              if (code.isEmpty || title.isEmpty) return;

                              final chosenDosen = dosenList.firstWhere(
                                (d) => d['email'] == selectedDosenEmail,
                                orElse: () => {
                                  'name': 'Dosen Pengampu',
                                  'email': selectedDosenEmail,
                                },
                              );

                              setModalState(() => isSaving = true);
                              try {
                                final payload = {
                                  'code': code,
                                  'title': title,
                                  'sks': sks,
                                  'lecturerEmail': chosenDosen['email'],
                                  'lecturerName': chosenDosen['name'],
                                  'updatedAt': FieldValue.serverTimestamp(),
                                };

                                if (docId == null) {
                                  await _db.collection('courses').add({
                                    ...payload,
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });
                                } else {
                                  await _db
                                      .collection('courses')
                                      .doc(docId)
                                      .update(payload);
                                }

                                if (ctx.mounted) Navigator.pop(ctx);
                              } catch (e) {
                                setModalState(() => isSaving = false);
                              }
                            },
                      icon: const Icon(Icons.save_rounded, size: 18),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      label: Text(
                        isSaving ? 'Menyimpan...' : 'Simpan Mata Kuliah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 760;

    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        titleSpacing: 16,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: borderColor),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.admin_panel_settings_rounded,
                size: 19,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Techify Admin Console',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                Text(
                  widget.controller.currentUser?.email ?? 'Administrator',
                  style: GoogleFonts.dmSans(fontSize: 11.5, color: subColor),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (widget.onLogout != null)
            IconButton(
              onPressed: widget.onLogout,
              tooltip: 'Keluar',
              icon: Icon(Icons.logout_rounded, color: subColor),
            ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: _selectedTabIndex == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                if (_selectedTabIndex == 1) {
                  await _openAddUserModal();
                } else {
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
                  await _openCourseFormModal(dosenList: dosenList);
                }
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                _selectedTabIndex == 1 ? 'Tambah Akun' : 'Tambah Mata Kuliah',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
              ),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            children: [
              // Navigation Pills
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isMobile ? 16 : 24,
                  16,
                  isMobile ? 16 : 24,
                  8,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildNavChip(
                        index: 0,
                        icon: Icons.dashboard_rounded,
                        label: 'Ringkasan',
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        subColor: subColor,
                      ),
                      const SizedBox(width: 8),
                      _buildNavChip(
                        index: 1,
                        icon: Icons.manage_accounts_rounded,
                        label: 'Pengguna & Role',
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        subColor: subColor,
                      ),
                      const SizedBox(width: 8),
                      _buildNavChip(
                        index: 2,
                        icon: Icons.menu_book_rounded,
                        label: 'Mata Kuliah',
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        subColor: subColor,
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: IndexedStack(
                  index: _selectedTabIndex,
                  children: [
                    _buildOverviewTab(
                      isMobile: isMobile,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      titleColor: titleColor,
                      subColor: subColor,
                    ),
                    _buildUsersTab(
                      isMobile: isMobile,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      titleColor: titleColor,
                      subColor: subColor,
                    ),
                    _buildCoursesTab(
                      isMobile: isMobile,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      titleColor: titleColor,
                      subColor: subColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavChip({
    required int index,
    required IconData icon,
    required String label,
    required Color surfaceColor,
    required Color borderColor,
    required Color subColor,
  }) {
    final selected = _selectedTabIndex == index;
    return ChoiceChip(
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: surfaceColor,
      side: BorderSide(color: selected ? AppColors.primary : borderColor),
      avatar: Icon(
        icon,
        size: 16,
        color: selected ? Colors.white : subColor,
      ),
      label: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : subColor,
        ),
      ),
      onSelected: (_) => setState(() => _selectedTabIndex = index),
    );
  }

  // TAB 1: RINGKASAN REAL-TIME
  Widget _buildOverviewTab({
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return StreamBuilder<QuerySnapshot>>(
      stream: _db.collection('users').snapshots(),
      builder: (context, userSnap) {
        final users = userSnap.data?.docs ?? [];
        final totalMahasiswa = users
            .where((u) => (u.data()['role'] ?? 'mahasiswa') == 'mahasiswa')
            .length;
        final totalDosen = users
            .where((u) => (u.data()['role'] ?? '') == 'dosen')
            .length;

        return StreamBuilder<QuerySnapshot>>(
          stream: _db.collection('courses').snapshots(),
          builder: (context, courseSnap) {
            final totalCourses = courseSnap.data?.docs.length ?? 0;

            return StreamBuilder<QuerySnapshot>>(
              stream: _db.collection('assignment_submissions').snapshots(),
              builder: (context, subSnap) {
                final totalSubmissions = subSnap.data?.docs.length ?? 0;

                return SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Statistik Sistem Akademik',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      GridView.count(
                        crossAxisCount: isMobile ? 2 : 4,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: isMobile ? 1.35 : 1.5,
                        children: [
                          _StatCard(
                            title: 'Mahasiswa',
                            value: '$totalMahasiswa',
                            icon: Icons.school_rounded,
                            accent: const Color(0xFF0284C7),
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                          ),
                          _StatCard(
                            title: 'Dosen Aktif',
                            value: '$totalDosen',
                            icon: Icons.co_present_rounded,
                            accent: AppColors.primary,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                          ),
                          _StatCard(
                            title: 'Mata Kuliah',
                            value: '$totalCourses',
                            icon: Icons.menu_book_rounded,
                            accent: const Color(0xFF7C3AED),
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                          ),
                          _StatCard(
                            title: 'Tugas Masuk',
                            value: '$totalSubmissions',
                            icon: Icons.assignment_turned_in_rounded,
                            accent: const Color(0xFFD97706),
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            titleColor: titleColor,
                            subColor: subColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Alur Kerja Cepat Admin',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '1. Buka tab "Pengguna & Role" untuk mengatur akun mana saja yang berstatus Dosen atau Mahasiswa.\n'
                              '2. Buka tab "Mata Kuliah" untuk membuat mata kuliah (misal PBO & Basis Data) dan menetapkan Dosen pengampunya.\n'
                              '3. Dosen otomatis melihat mata kuliah yang ditugaskan saat login ke Dashboard Dosen.',
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                height: 1.55,
                                color: subColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // TAB 2: MANAJEMEN PENGGUNA & ROLE
  Widget _buildUsersTab({
    required bool isMobile,
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return StreamBuilder<QuerySnapshot>>(
      stream: _db.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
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
            isMobile ? 16 : 24,
            12,
            isMobile ? 16 : 24,
            96,
          ),
          children: [
            TextField(
              onChanged: (v) =>
                  setState(() => _searchQuery = v.trim().toLowerCase()),
              style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: subColor),
                hintText: 'Cari nama atau email pengguna...',
                hintStyle: GoogleFonts.dmSans(fontSize: 13, color: subColor),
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
                children: ['Semua', 'Mahasiswa', 'Dosen', 'Admin'].map((r) {
                  final active = _roleFilter == r;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: active,
                      selectedColor: AppColors.primary.withValues(alpha: 0.18),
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
                      onSelected: (_) => setState(() => _roleFilter = r),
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
                    'Belum ada data pengguna yang cocok.',
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: subColor),
                  ),
                ),
              )
            else
              ...filtered.map((doc) {
                final d = doc.data();
                final name = (d['name'] ?? 'Pengguna').toString();
                final email = (d['email'] ?? doc.id).toString();
                final role = (d['role'] ?? 'mahasiswa').toString();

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
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: role == 'admin'
                            ? const Color(0xFF7C3AED)
                            : (role == 'dosen'
                                  ? AppColors.primary
                                  : const Color(0xFF0284C7)),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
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
                        value: ['mahasiswa', 'dosen', 'admin'].contains(role)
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
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  // TAB 3: MANAJEMEN MATA KULIAH
  Widget _buildCoursesTab({
    required bool isMobile,
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return StreamBuilder<QuerySnapshot>>(
      stream: _db
          .collection('courses')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final courses = snapshot.data?.docs ?? [];
        if (courses.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Belum ada mata kuliah.\nTekan tombol "+ Tambah Mata Kuliah" di kanan bawah.',
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(fontSize: 13.5, color: subColor),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 24,
            12,
            isMobile ? 16 : 24,
            96,
          ),
          itemCount: courses.length,
          itemBuilder: (context, idx) {
            final doc = courses[idx];
            final d = doc.data();
            final code = (d['code'] ?? 'MK').toString();
            final title = (d['title'] ?? 'Mata Kuliah').toString();
            final sks = (d['sks'] ?? 3).toString();
            final lecturerName = (d['lecturerName'] ?? 'Belum ditentukan')
                .toString();

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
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
                          'Dosen: $lecturerName · $sks SKS',
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus Mata Kuliah',
                    onPressed: () => _db.collection('courses').doc(doc.id).delete(),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red.shade400,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;
  final Color surfaceColor;
  final Color borderColor;
  final Color titleColor;
  final Color subColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
    required this.surfaceColor,
    required this.borderColor,
    required this.titleColor,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}