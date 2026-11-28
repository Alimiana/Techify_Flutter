import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/curriculum_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

enum _ProfileSubPage {
  main,
  editProfile,
  accountSecurity,
  helpCenter,
  aboutTechify,
}

class _AvatarPreset {
  final Color bgColor;
  final Color ringColor;
  final IconData? icon;

  const _AvatarPreset({
    required this.bgColor,
    required this.ringColor,
    this.icon,
  });
}

class ProfileScreen extends StatefulWidget {
  final TechfiyController controller;
  final VoidCallback onOpenKelas;
  final VoidCallback onOpenMateri;
  final VoidCallback onOpenTugas;
  final VoidCallback onOpenManualBook;
  final VoidCallback onToggleLanguage;
  final ValueChanged<bool> onToggleDarkMode;
  final bool isDarkMode;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onOpenKelas,
    required this.onOpenMateri,
    required this.onOpenTugas,
    required this.onOpenManualBook,
    required this.onToggleLanguage,
    required this.onToggleDarkMode,
    required this.isDarkMode,
    required this.onLogout,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  _ProfileSubPage _subPage = _ProfileSubPage.main;

  // Data Profil Mahasiswa
  String _studentName = 'Alimiana';
  String _email = '25050974149@mhs.unesa.ac.id';
  String _phone = '+62 812-3456-7890';
  String _city = 'Surabaya, Jawa Timur';
  String _nim = '25050974149';
  String _studyProgram = 'Pendidikan Teknologi Informasi';
  int _selectedAvatarIndex = 0;
  bool _notificationsEnabled = true;

  // Controller Form Edit Profil
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _nimCtrl;
  late TextEditingController _prodiCtrl;

  // Controller Form Keamanan Akun
  final TextEditingController _currentPassCtrl = TextEditingController(
    text: '123456',
  );
  final TextEditingController _newPassCtrl = TextEditingController();

  static const List<_AvatarPreset> _avatarPresets = [
    _AvatarPreset(
      bgColor: Color(0xFF0E7A5F),
      ringColor: Color(0xFF10B981),
      icon: null, // Inisial AL
    ),
    _AvatarPreset(
      bgColor: Color(0xFF1E293B),
      ringColor: Color(0xFFF59E0B),
      icon: Icons.person_rounded,
    ),
    _AvatarPreset(
      bgColor: Color(0xFF0F172A),
      ringColor: Color(0xFF38BDF8),
      icon: Icons.face_retouching_natural_rounded,
    ),
    _AvatarPreset(
      bgColor: Color(0xFF059669),
      ringColor: Color(0xFF6EE7B7),
      icon: Icons.school_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final userName = widget.controller.currentUser?.name;
    if (userName != null && userName.trim().isNotEmpty) {
      _studentName = userName.trim();
    }
    _nameCtrl = TextEditingController(text: _studentName);
    _emailCtrl = TextEditingController(text: _email);
    _phoneCtrl = TextEditingController(text: _phone);
    _cityCtrl = TextEditingController(text: _city);
    _nimCtrl = TextEditingController(text: _nim);
    _prodiCtrl = TextEditingController(text: _studyProgram);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _nimCtrl.dispose();
    _prodiCtrl.dispose();
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  String get _initials {
    final parts = _studentName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (_studentName.trim().length >= 2) {
      return _studentName.trim().substring(0, 2).toUpperCase();
    }
    return 'AL';
  }

  void _openEditProfilePage() {
    _nameCtrl.text = _studentName;
    _emailCtrl.text = _email;
    _phoneCtrl.text = _phone;
    _cityCtrl.text = _city;
    _nimCtrl.text = _nim;
    _prodiCtrl.text = _studyProgram;
    setState(() {
      _subPage = _ProfileSubPage.editProfile;
    });
  }

  void _saveProfileChanges(bool isEn) {
    setState(() {
      if (_nameCtrl.text.trim().isNotEmpty) {
        _studentName = _nameCtrl.text.trim();
      }
      if (_emailCtrl.text.trim().isNotEmpty) {
        _email = _emailCtrl.text.trim();
      }
      if (_phoneCtrl.text.trim().isNotEmpty) {
        _phone = _phoneCtrl.text.trim();
      }
      if (_cityCtrl.text.trim().isNotEmpty) {
        _city = _cityCtrl.text.trim();
      }
      if (_nimCtrl.text.trim().isNotEmpty) {
        _nim = _nimCtrl.text.trim();
      }
      if (_prodiCtrl.text.trim().isNotEmpty) {
        _studyProgram = _prodiCtrl.text.trim();
      }
      _subPage = _ProfileSubPage.main;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        content: Text(
          isEn
              ? 'Profile changes saved successfully!'
              : 'Perubahan profil berhasil disimpan!',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _updatePassword(bool isEn) {
    final newPass = _newPassCtrl.text.trim();
    if (newPass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            isEn
                ? 'New password must be at least 6 characters.'
                : 'Kata sandi baru minimal harus terdiri dari 6 karakter.',
            style: GoogleFonts.dmSans(fontWeight: FontWeight.w500),
          ),
        ),
      );
      return;
    }

    _newPassCtrl.clear();
    setState(() {
      _subPage = _ProfileSubPage.main;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        content: Text(
          isEn
              ? 'Account password updated successfully!'
              : 'Kata sandi akun berhasil diperbarui!',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildAvatarCircle({
    required double size,
    required double fontSize,
    int? presetIndex,
  }) {
    final idx = presetIndex ?? _selectedAvatarIndex;
    final preset = _avatarPresets[idx % _avatarPresets.length];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: preset.bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: preset.ringColor, width: 2.5),
      ),
      child: Center(
        child: preset.icon == null
            ? Text(
                _initials,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              )
            : Icon(preset.icon, size: fontSize * 1.15, color: preset.ringColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 680;

    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    Widget activeView;
    switch (_subPage) {
      case _ProfileSubPage.editProfile:
        activeView = _buildEditProfileView(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
        break;
      case _ProfileSubPage.accountSecurity:
        activeView = _buildAccountSecurityView(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
        break;
      case _ProfileSubPage.helpCenter:
        activeView = _buildHelpCenterView(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
        break;
      case _ProfileSubPage.aboutTechify:
        activeView = _buildAboutTechifyView(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
        break;
      case _ProfileSubPage.main:
        activeView = _buildMainProfileView(
          isEn: isEn,
          isDark: isDark,
          isMobile: isMobile,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          subColor: subColor,
        );
        break;
    }

    return Container(
      color: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 28,
          isMobile ? 16 : 24,
          isMobile ? 16 : 28,
          40,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: activeView,
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // HALAMAN UTAMA PROFIL
  // =========================================================================
  Widget _buildMainProfileView({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final courses = CurriculumRepository.courses;
    final totalChapters = courses.fold<int>(
      0,
      (sum, c) => sum + c.chapters.length,
    );
    final completedChapters = courses.fold<int>(
      0,
      (sum, c) => sum + c.completedChaptersCount,
    );
    final submittedTasks = courses.fold<int>(
      0,
      (sum, c) => sum + c.submittedAssignmentsCount,
    );
    final quizAndTasksCount = (submittedTasks + 1).clamp(1, 99);
    final progressRatio = totalChapters == 0
        ? 0.0
        : completedChapters / totalChapters;
    final progressPct = (progressRatio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEn ? 'Profile' : 'Profil',
          style: GoogleFonts.plusJakartaSans(
            fontSize: isMobile ? 21 : 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: titleColor,
          ),
        ),

        const SizedBox(height: 18),

        // Kartu 1: Identitas Mahasiswa + Tombol Edit Profil
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 22),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              _buildAvatarCircle(
                size: isMobile ? 54 : 64,
                fontSize: isMobile ? 18 : 21,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _studentName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: isMobile ? 17 : 19,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDFA),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFF99F6E4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.school_outlined,
                                size: 13,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isEn ? 'Student' : 'Mahasiswa',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIM $_nim',
                      style: GoogleFonts.dmSans(
                        fontSize: 12.5,
                        color: subColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _studyProgram,
                      style: GoogleFonts.dmSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _openEditProfilePage,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 15,
                  color: AppColors.primary,
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : const Color(0xFFF0FDFA),
                  side: const BorderSide(color: Color(0xFF99F6E4)),
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 10 : 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                label: Text(
                  isEn ? 'Edit Profile' : 'Edit Profil',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Kartu 2: Progres Belajar (Otomatis navigasi ke Kelas, Materi, Tugas)
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: widget.onOpenMateri,
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEn ? 'Learning progress' : 'Progres belajar',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '$progressPct%',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 17,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressRatio,
                  minHeight: 7,
                  backgroundColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _ProgressMetricBox(
                      value: '${courses.length}',
                      label: isEn ? 'Active classes' : 'Kelas aktif',
                      isDark: isDark,
                      borderColor: borderColor,
                      titleColor: titleColor,
                      subColor: subColor,
                      onTap: widget.onOpenKelas,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProgressMetricBox(
                      value: '$completedChapters/$totalChapters',
                      label: isEn ? 'Lessons done' : 'Materi selesai',
                      isDark: isDark,
                      borderColor: borderColor,
                      titleColor: titleColor,
                      subColor: subColor,
                      onTap: widget.onOpenMateri,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProgressMetricBox(
                      value: '$quizAndTasksCount',
                      label: isEn ? 'Tasks & quizzes' : 'Tugas & kuis',
                      isDark: isDark,
                      borderColor: borderColor,
                      titleColor: titleColor,
                      subColor: subColor,
                      onTap: widget.onOpenTugas,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Kartu 3: Data Akademik
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEn ? 'Academic Data' : 'Data Akademik',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 15,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isEn ? 'Active' : 'Aktif',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _AcademicInfoRow(
                label: isEn ? 'Study Program' : 'Program Studi',
                value: _studyProgram,
                titleColor: titleColor,
                subColor: subColor,
                borderColor: borderColor,
              ),
              _AcademicInfoRow(
                label: isEn ? 'Faculty' : 'Fakultas',
                value: 'Fakultas Teknik',
                titleColor: titleColor,
                subColor: subColor,
                borderColor: borderColor,
              ),
              _AcademicInfoRow(
                label: 'NIM',
                value: _nim,
                titleColor: titleColor,
                subColor: subColor,
                borderColor: borderColor,
              ),
              _AcademicInfoRow(
                label: isEn ? 'Cohort Year' : 'Angkatan',
                value: '2025',
                titleColor: titleColor,
                subColor: subColor,
                borderColor: borderColor,
              ),
              _AcademicInfoRow(
                label: isEn ? 'Active Semester' : 'Semester Aktif',
                value: 'Gasal 2026/2027 · Semester 3',
                titleColor: titleColor,
                subColor: subColor,
                borderColor: borderColor,
              ),
              _AcademicInfoRow(
                label: isEn ? 'Academic Advisor' : 'Dosen Wali',
                value: 'Dr. Andi Saputra, M.Kom.',
                titleColor: titleColor,
                subColor: subColor,
                borderColor: borderColor,
                showDivider: false,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Kartu 4: Akun & Preferensi
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn ? 'Account & preferences' : 'Akun & preferensi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 10),
              _PreferenceTile(
                icon: Icons.shield_outlined,
                iconBg: const Color(0xFFF1F5F9),
                iconColor: const Color(0xFF475569),
                label: isEn ? 'Account Security' : 'Keamanan Akun',
                titleColor: titleColor,
                borderColor: borderColor,
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: subColor,
                ),
                onTap: () =>
                    setState(() => _subPage = _ProfileSubPage.accountSecurity),
              ),
              _PreferenceTile(
                icon: Icons.language_rounded,
                iconBg: const Color(0xFFF0FDFA),
                iconColor: AppColors.primary,
                label: isEn ? 'Language' : 'Bahasa',
                titleColor: titleColor,
                borderColor: borderColor,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEn ? 'English (EN)' : 'Indonesia (ID)',
                      style: GoogleFonts.dmSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: subColor,
                    ),
                  ],
                ),
                onTap: widget.onToggleLanguage,
              ),
              _PreferenceTile(
                icon: Icons.nightlight_round_outlined,
                iconBg: const Color(0xFFF1F5F9),
                iconColor: const Color(0xFF475569),
                label: isEn ? 'Dark Mode' : 'Mode Gelap',
                titleColor: titleColor,
                borderColor: borderColor,
                trailing: Switch(
                  value: widget.isDarkMode,
                  activeColor: AppColors.primary,
                  onChanged: widget.onToggleDarkMode,
                ),
              ),
              _PreferenceTile(
                icon: Icons.notifications_none_rounded,
                iconBg: const Color(0xFFFFFBEB),
                iconColor: const Color(0xFFD97706),
                label: isEn ? 'Notifications' : 'Notifikasi',
                titleColor: titleColor,
                borderColor: borderColor,
                showDivider: false,
                trailing: Switch(
                  value: _notificationsEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _notificationsEnabled = v),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Kartu 5: Bantuan & Informasi
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn ? 'Help & information' : 'Bantuan & informasi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 10),
              _PreferenceTile(
                icon: Icons.menu_book_outlined,
                iconBg: const Color(0xFFF1F5F9),
                iconColor: const Color(0xFF475569),
                label: 'Manual Book',
                titleColor: titleColor,
                borderColor: borderColor,
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: subColor,
                ),
                onTap: widget.onOpenManualBook,
              ),
              _PreferenceTile(
                icon: Icons.help_outline_rounded,
                iconBg: const Color(0xFFF1F5F9),
                iconColor: const Color(0xFF475569),
                label: isEn ? 'Help Center' : 'Pusat Bantuan',
                titleColor: titleColor,
                borderColor: borderColor,
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: subColor,
                ),
                onTap: () =>
                    setState(() => _subPage = _ProfileSubPage.helpCenter),
              ),
              _PreferenceTile(
                icon: Icons.info_outline_rounded,
                iconBg: const Color(0xFFF1F5F9),
                iconColor: const Color(0xFF475569),
                label: isEn ? 'About Techify' : 'Tentang Techify',
                titleColor: titleColor,
                borderColor: borderColor,
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: subColor,
                ),
                onTap: () =>
                    setState(() => _subPage = _ProfileSubPage.aboutTechify),
              ),
              _PreferenceTile(
                icon: Icons.refresh_rounded,
                iconBg: const Color(0xFFF1F5F9),
                iconColor: const Color(0xFF475569),
                label: isEn ? 'Reset Demo Progress' : 'Reset Progres Demo',
                titleColor: titleColor,
                borderColor: borderColor,
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: subColor,
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: AppColors.primary,
                      content: Text(
                        isEn
                            ? 'Demo progress state refreshed.'
                            : 'Progres demo berhasil disegarkan.',
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
                      ),
                    ),
                  );
                },
              ),
              _PreferenceTile(
                icon: Icons.logout_rounded,
                iconBg: const Color(0xFFFFF1F2),
                iconColor: const Color(0xFFE11D48),
                label: isEn ? 'Log Out' : 'Keluar Akun',
                titleColor: const Color(0xFFE11D48),
                borderColor: borderColor,
                showDivider: false,
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: Color(0xFFE11D48),
                ),
                onTap: widget.onLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // SUB-HALAMAN 1: EDIT PROFIL (Sesuai Tangkapan Layar AI Studio)
  // =========================================================================
  Widget _buildEditProfileView({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SubPageTopBar(
          title: isEn ? 'Edit Profile' : 'Edit Profil',
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          onBack: () => setState(() => _subPage = _ProfileSubPage.main),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 18 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn ? 'PROFILE PHOTO' : 'FOTO PROFIL',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: subColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildAvatarCircle(size: 64, fontSize: 21),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedAvatarIndex =
                            (_selectedAvatarIndex + 1) % _avatarPresets.length;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.primary,
                          content: Text(
                            isEn
                                ? 'Profile avatar updated!'
                                : 'Foto avatar profil diperbarui!',
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.upload_outlined, size: 17),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    label: Text(
                      isEn ? 'Upload from Device' : 'Unggah dari Perangkat',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                isEn ? 'Or choose an avatar' : 'Atau pilih avatar',
                style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(_avatarPresets.length, (idx) {
                  final selected = _selectedAvatarIndex == idx;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => setState(() => _selectedAvatarIndex = idx),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: _buildAvatarCircle(
                          size: 36,
                          fontSize: 13,
                          presetIndex: idx,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 18),

              // INFORMASI PRIBADI
              Text(
                isEn ? 'PERSONAL INFORMATION' : 'INFORMASI PRIBADI',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: subColor,
                ),
              ),
              const SizedBox(height: 14),
              _LabeledInputField(
                label: isEn ? 'Full Name' : 'Nama lengkap',
                controller: _nameCtrl,
                isDark: isDark,
                borderColor: borderColor,
                titleColor: titleColor,
              ),
              const SizedBox(height: 14),
              _LabeledInputField(
                label: 'Email',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                isDark: isDark,
                borderColor: borderColor,
                titleColor: titleColor,
              ),
              const SizedBox(height: 14),
              if (isMobile) ...[
                _LabeledInputField(
                  label: isEn ? 'Phone Number' : 'Nomor Telepon',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  isDark: isDark,
                  borderColor: borderColor,
                  titleColor: titleColor,
                ),
                const SizedBox(height: 14),
                _LabeledInputField(
                  label: isEn ? 'City / Domicile' : 'Domisili',
                  controller: _cityCtrl,
                  isDark: isDark,
                  borderColor: borderColor,
                  titleColor: titleColor,
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: _LabeledInputField(
                        label: isEn ? 'Phone Number' : 'Nomor Telepon',
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        isDark: isDark,
                        borderColor: borderColor,
                        titleColor: titleColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _LabeledInputField(
                        label: isEn ? 'City / Domicile' : 'Domisili',
                        controller: _cityCtrl,
                        isDark: isDark,
                        borderColor: borderColor,
                        titleColor: titleColor,
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 20),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 18),

              // DATA AKADEMIK
              Text(
                isEn ? 'ACADEMIC DATA' : 'DATA AKADEMIK',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: subColor,
                ),
              ),
              const SizedBox(height: 14),
              if (isMobile) ...[
                _LabeledInputField(
                  label: 'NIM',
                  controller: _nimCtrl,
                  isDark: isDark,
                  borderColor: borderColor,
                  titleColor: titleColor,
                ),
                const SizedBox(height: 14),
                _LabeledInputField(
                  label: isEn ? 'Study Program' : 'Program Studi',
                  controller: _prodiCtrl,
                  isDark: isDark,
                  borderColor: borderColor,
                  titleColor: titleColor,
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: _LabeledInputField(
                        label: 'NIM',
                        controller: _nimCtrl,
                        isDark: isDark,
                        borderColor: borderColor,
                        titleColor: titleColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _LabeledInputField(
                        label: isEn ? 'Study Program' : 'Program Studi',
                        controller: _prodiCtrl,
                        isDark: isDark,
                        borderColor: borderColor,
                        titleColor: titleColor,
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _saveProfileChanges(isEn),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEn ? 'Save Changes' : 'Simpan Perubahan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // SUB-HALAMAN 2: KEAMANAN AKUN (Sesuai Tangkapan Layar AI Studio)
  // =========================================================================
  Widget _buildAccountSecurityView({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SubPageTopBar(
          title: isEn ? 'Account Security' : 'Keamanan Akun',
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          onBack: () => setState(() => _subPage = _ProfileSubPage.main),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 18 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner Email Terdaftar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? AppColors.primary.withValues(alpha: 0.35)
                        : const Color(0xFFCCFBF1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 17,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEn
                            ? 'Registered email: $_email'
                            : 'Email terdaftar: $_email',
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              _LabeledInputField(
                label: isEn ? 'Current Password' : 'Kata Sandi Saat Ini',
                controller: _currentPassCtrl,
                obscureText: true,
                isDark: isDark,
                borderColor: borderColor,
                titleColor: titleColor,
              ),

              const SizedBox(height: 16),

              _LabeledInputField(
                label: isEn ? 'New Password' : 'Kata Sandi Baru',
                hintText: isEn ? 'Minimum 6 characters' : 'Minimal 6 karakter',
                controller: _newPassCtrl,
                obscureText: true,
                isDark: isDark,
                borderColor: borderColor,
                titleColor: titleColor,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _updatePassword(isEn),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEn ? 'Update Password' : 'Perbarui Kata Sandi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // SUB-HALAMAN 3: PUSAT BANTUAN (Sesuai Tangkapan Layar AI Studio)
  // =========================================================================
  Widget _buildHelpCenterView({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SubPageTopBar(
          title: isEn ? 'Help Center' : 'Pusat Bantuan',
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          onBack: () => setState(() => _subPage = _ProfileSubPage.main),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 18 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn
                    ? 'If you encounter issues accessing classes or schedules, contact the Information Technology Education department admin or open the Discussion forum on the relevant course.'
                    : 'Jika menemui kendala akses kelas atau jadwal kuliah, hubungi admin jurusan Pendidikan Teknologi Informasi atau buka forum Diskusi pada mata kuliah terkait.',
                style: GoogleFonts.dmSans(
                  fontSize: 13.5,
                  height: 1.55,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn
                          ? 'Academic Support Service'
                          : 'Layanan Bantuan Akademik',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Email: helpdesk@techify.ac.id',
                      style: GoogleFonts.dmSans(
                        fontSize: 12.5,
                        color: subColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isEn
                          ? 'Service Hours: Monday–Friday, 08:00–16:00 WIB'
                          : 'Jam Layanan: Senin–Jumat, 08.00–16.00 WIB',
                      style: GoogleFonts.dmSans(
                        fontSize: 12.5,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // SUB-HALAMAN 4: TENTANG TECHIFY (Rinci & Terstruktur Sesuai AI Studio)
  // =========================================================================
  Widget _buildAboutTechifyView({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final features = isEn
        ? [
            (
              'XP & 7-Day Check-in',
              'Earn XP from daily check-ins, reading chapters, watching lessons, and completing quizzes to level up.',
            ),
            (
              'Schedule & QR Attendance',
              'View weekly lecture timetables, scan class QR codes, and inspect detailed 15-meeting attendance logs.',
            ),
            (
              'Materials & Assignments',
              'Read structured chapter modules and submit assignments with notes, links, and file attachments.',
            ),
            (
              'Pretest & Posttest per Chapter',
              'Measure initial understanding before studying and evaluate mastery after finishing each module.',
            ),
            (
              'Video Learning',
              'Watch curated YouTube video tutorials mapped directly to every course and chapter.',
            ),
            (
              'Discussion Forum',
              'Ask questions, share code or concepts, and collaborate directly with lecturers and classmates.',
            ),
          ]
        : [
            (
              'XP & Check-in 7 Hari',
              'Kumpulkan poin XP dari presensi harian, membaca modul bab, menonton video, dan menyelesaikan kuis untuk naik level.',
            ),
            (
              'Jadwal & Presensi QR',
              'Pantau jadwal perkuliahan mingguan, pindai kode QR di kelas, serta cek rekap 15 pertemuan secara transparan.',
            ),
            (
              'Materi & Tugas',
              'Pelajari modul ajar terstruktur per bab dan kumpulkan tugas lengkap dengan catatan, tautan, maupun berkas lampiran.',
            ),
            (
              'Pretest & Posttest per Bab',
              'Ukur pemahaman awal sebelum belajar dan evaluasi penguasaan materi setelah menyelesaikan setiap bab.',
            ),
            (
              'Video Belajar',
              'Akses video pembelajaran YouTube yang terhubung langsung dengan setiap mata kuliah dan bab.',
            ),
            (
              'Forum Diskusi',
              'Ajukan pertanyaan, diskusikan studi kasus, dan berkolaborasi langsung dengan dosen maupun teman sekelas.',
            ),
          ];

    final courses = CurriculumRepository.courses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SubPageTopBar(
          title: isEn ? 'About Techify' : 'Tentang Techify',
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          titleColor: titleColor,
          onBack: () => setState(() => _subPage = _ProfileSubPage.main),
        ),
        const SizedBox(height: 20),

        // Kartu Deskripsi Platform & Alur Belajar Terarah
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 18 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'T',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Techify LMS · v1.0.0',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        Text(
                          isEn
                              ? 'Information Technology Education · Faculty of Engineering'
                              : 'Pendidikan Teknologi Informasi · Fakultas Teknik',
                          style: GoogleFonts.dmSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                isEn
                    ? 'Techify is an interactive Learning Management System designed to guide students through a structured learning flow: starting with a Pretest, reading Chapter Modules, watching Video Lessons, practicing in Discussion forums, submitting Assignments, and validating mastery via Posttest.'
                    : 'Techify adalah platform Learning Management System (LMS) interaktif yang dirancang untuk mendukung alur belajar terarah mahasiswa: dimulai dari Pretest, membaca Modul Bab, menonton Video Belajar, berdiskusi di Forum, mengumpulkan Tugas, hingga evaluasi akhir melalui Posttest.',
                style: GoogleFonts.dmSans(
                  fontSize: 13.5,
                  height: 1.6,
                  color: titleColor,
                ),
              ),

              const SizedBox(height: 20),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 18),

              // 6 Fitur Utama
              Text(
                isEn
                    ? 'Six Core Platform Features'
                    : 'Enam Fitur Utama Platform',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              ...features.map(
                (item) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$2,
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          height: 1.45,
                          color: subColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 18),

              // Cakupan 6 Mata Kuliah
              Text(
                isEn
                    ? 'Active Semester Course Coverage (6 Courses)'
                    : 'Cakupan Enam Mata Kuliah Semester Aktif',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: courses.map((course) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primary.withValues(alpha: 0.14)
                          : const Color(0xFFF0FDFA),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? AppColors.primary.withValues(alpha: 0.35)
                            : const Color(0xFF99F6E4),
                      ),
                    ),
                    child: Text(
                      '${course.code} · ${isEn ? course.titleEn : course.titleId}',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 14),

              Text(
                isEn
                    ? 'System & Support: Dual-language (ID/EN), Adaptive Light & Dark Theme · Helpdesk: helpdesk@techify.ac.id'
                    : 'Informasi Sistem & Dukungan: Dwi-bahasa (ID/EN), Tema Terang & Mode Gelap Adaptif · Bantuan: helpdesk@techify.ac.id',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  height: 1.5,
                  color: subColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubPageTopBar extends StatelessWidget {
  final String title;
  final Color surfaceColor;
  final Color borderColor;
  final Color titleColor;
  final VoidCallback onBack;

  const _SubPageTopBar({
    required this.title,
    required this.surfaceColor,
    required this.borderColor,
    required this.titleColor,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                  color: titleColor,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: titleColor,
          ),
        ),
      ],
    );
  }
}

class _LabeledInputField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool isDark;
  final Color borderColor;
  final Color titleColor;

  const _LabeledInputField({
    required this.label,
    required this.controller,
    required this.isDark,
    required this.borderColor,
    required this.titleColor,
    this.hintText,
    this.keyboardType,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.dmSans(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            filled: true,
            fillColor: isDark ? AppColors.darkSurfaceElevated : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressMetricBox extends StatelessWidget {
  final String value;
  final String label;
  final bool isDark;
  final Color borderColor;
  final Color titleColor;
  final Color subColor;
  final VoidCallback onTap;

  const _ProgressMetricBox({
    required this.value,
    required this.label,
    required this.isDark,
    required this.borderColor,
    required this.titleColor,
    required this.subColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? AppColors.darkSurfaceElevated : const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                        fontSize: 11.5,
                        color: subColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 14, color: subColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AcademicInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color titleColor;
  final Color subColor;
  final Color borderColor;
  final bool showDivider;

  const _AcademicInfoRow({
    required this.label,
    required this.value,
    required this.titleColor,
    required this.subColor,
    required this.borderColor,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: GoogleFonts.dmSans(fontSize: 13, color: subColor),
                ),
              ),
              Expanded(
                flex: 6,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: borderColor),
      ],
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final Color titleColor;
  final Color borderColor;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const _PreferenceTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.titleColor,
    required this.borderColor,
    required this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, color: borderColor),
      ],
    );
  }
}
