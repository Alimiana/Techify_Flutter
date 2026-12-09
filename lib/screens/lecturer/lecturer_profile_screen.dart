// ============================================================================
//  PROFIL DOSEN TECHIFY  (satu file, berdiri sendiri)
//  Simpan sebagai: lib/screens/lecturer/lecturer_profile_page.dart
//  Hanya bergantung pada: TechfiyController, AppColors, google_fonts.
// ============================================================================
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:techfiy_app/state/techfiy_controller.dart';
import 'package:techfiy_app/theme/app_theme.dart';

/// Data profil dosen (disimpan sementara selama aplikasi berjalan).
class LecturerProfileStore {
  /// Foto profil (disimpan di memori selama aplikasi berjalan).
  static Uint8List? photoBytes;
  static String nidn = '0012038801';
  static String email = 'alifahkusumma117@gmail.com';
  static String phone = '0812-3456-7890';
  static String department = 'Pendidikan Teknologi Informasi';
  static String expertise = 'Pemrograman, Basis Data, Rekayasa Perangkat Lunak';
  static String bio =
      'Dosen pengampu mata kuliah pemrograman dan sistem informasi. '
      'Tertarik pada pembelajaran berbasis proyek.';
}

class LecturerProfilePage extends StatefulWidget {
  final TechfiyController controller;

  const LecturerProfilePage({super.key, required this.controller});

  @override
  State<LecturerProfilePage> createState() => _LecturerProfilePageState();
}

class _LecturerProfilePageState extends State<LecturerProfilePage> {
  TechfiyController get c => widget.controller;

  // ── warna mengikuti mode terang/gelap ──
  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _surface => _dark ? AppColors.darkSurface : AppColors.surfaceWhite;
  Color get _border => _dark ? AppColors.darkBorder : AppColors.borderLight;
  Color get _title =>
      _dark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get _sub =>
      _dark ? AppColors.darkTextSecondary : AppColors.textMuted;
  Color get _accent => _dark ? AppColors.darkPrimary : AppColors.primary;

  String get _name =>
      c.currentUser?.name.trim().isNotEmpty == true
          ? c.currentUser!.name.trim()
          : c.t('Akun Dosen', 'Lecturer Account');

  String get _initials {
    final parts = _name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    final list = parts.toList();
    if (list.isEmpty) return 'DS';
    if (list.length == 1) {
      return list.first.substring(0, list.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (list[0][0] + list[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 940),
              child: LayoutBuilder(
                builder: (context, box) {
                  final left = [_contactCard(), _aboutCard()];
                  final right = [_settingsCard(), _logoutButton()];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(),
                      const SizedBox(height: 16),
                      if (box.maxWidth >= 700)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _stack(left)),
                            const SizedBox(width: 16),
                            Expanded(flex: 2, child: _stack(right)),
                          ],
                        )
                      else
                        _stack([...left, ...right]),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _stack(List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          items[i],
        ],
      ],
    );
  }

  // ───────────────────────── Foto profil ─────────────────────────
  Widget _avatar(double radius, Uint8List? bytes) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary,
      backgroundImage: bytes != null ? MemoryImage(bytes) : null,
      child: bytes == null
          ? Text(
        _initials,
        style: GoogleFonts.plusJakartaSans(
          fontSize: radius * 0.6,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      )
          : null,
    );
  }

  Future<Uint8List?> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (picked == null) return null;
      return await picked.readAsBytes();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(c.t('Gagal memilih foto. Coba lagi.',
                'Could not pick the photo. Try again.')),
          ),
        );
      }
      return null;
    }
  }

  /// Ganti foto langsung dari ikon kamera di header.
  Future<void> _changePhotoQuick() async {
    final bytes = await _pickImage();
    if (bytes == null || !mounted) return;
    LecturerProfileStore.photoBytes = bytes;
    c.updateUserName(_name); // memicu rebuild agar sidebar ikut berubah
    setState(() {});
  }

  // ───────────────────────── Header ─────────────────────────
  Widget _header() {
    const bannerHeight = 120.0;
    const avatarBox = 112.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _banner(bannerHeight),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 68, 24, 24),
                child: Column(
                  children: [
                    Text(
                      _name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _title,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      LecturerProfileStore.department,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(fontSize: 14, color: _sub),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _badge(Icons.verified_rounded,
                            c.t('Dosen', 'Lecturer')),
                        if (LecturerProfileStore.nidn.isNotEmpty)
                          _badge(Icons.badge_outlined,
                              'NIDN ${LecturerProfileStore.nidn}'),
                      ],
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _openEdit,
                      icon: const Icon(Icons.edit_rounded, size: 16),
                      label: Text(
                        c.t('Edit Profil', 'Edit Profile'),
                        style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: bannerHeight - avatarBox / 2,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: avatarBox,
                height: avatarBox,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _surface,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: _avatar(52, LecturerProfileStore.photoBytes),
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Material(
                        color: _accent,
                        shape: CircleBorder(
                            side: BorderSide(color: _surface, width: 3)),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _changePhotoQuick,
                          child: Tooltip(
                            message: c.t('Ganti Foto', 'Change Photo'),
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(Icons.photo_camera_rounded,
                                  size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Sampul gradasi dengan hiasan lingkaran.
  Widget _banner(double height) {
    Widget circle(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.10),
      ),
    );

    return Container(
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primaryLight],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -50, right: -20, child: circle(160)),
          Positioned(bottom: -40, right: 110, child: circle(90)),
          Positioned(bottom: -60, left: -30, child: circle(130)),
        ],
      ),
    );
  }

  Widget _badge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: _accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Informasi ─────────────────────────
  Widget _contactCard() {
    return _section(
      c.t('Informasi Dosen', 'Lecturer Information'),
      [
        _infoRow(Icons.badge_outlined, 'NIDN', LecturerProfileStore.nidn,
            AppColors.tealFg),
        _infoRow(Icons.mail_outline_rounded, 'Email',
            LecturerProfileStore.email, AppColors.skyFg),
        _infoRow(Icons.phone_outlined, c.t('No. Telepon', 'Phone'),
            LecturerProfileStore.phone, AppColors.emeraldFg),
        _infoRow(
            Icons.apartment_rounded,
            c.t('Program Studi', 'Department'),
            LecturerProfileStore.department,
            AppColors.violetFg),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value, Color color) {
    // Di mode gelap warna ikon dicerahkan agar tetap terbaca.
    final fg = _dark ? Color.lerp(color, Colors.white, 0.45)! : color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: fg),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.dmSans(fontSize: 12, color: _sub)),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '-' : value,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _title,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutCard() {
    final skills = LecturerProfileStore.expertise
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return _section(
      c.t('Tentang Saya', 'About Me'),
      [
        Text(
          LecturerProfileStore.bio.isEmpty ? '-' : LecturerProfileStore.bio,
          style: GoogleFonts.dmSans(fontSize: 14, height: 1.6, color: _title),
        ),
        const SizedBox(height: 18),
        Text(
          c.t('Bidang Keahlian', 'Expertise'),
          style: GoogleFonts.dmSans(fontSize: 12, color: _sub),
        ),
        const SizedBox(height: 8),
        if (skills.isEmpty)
          Text('-', style: GoogleFonts.dmSans(color: _title))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in skills)
                _badge(Icons.auto_awesome_rounded, skill),
            ],
          ),
      ],
    );
  }

  Widget _section(String title, List<Widget> children) {
    return _card(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _title,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  // ───────────────────────── Pengaturan ─────────────────────────
  Widget _settingsCard() {
    return _card(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Column(
        children: [
          _menuRow(
            icon: Icons.person_outline_rounded,
            label: c.t('Edit Profil', 'Edit Profile'),
            onTap: _openEdit,
          ),
          Divider(height: 1, color: _border),
          _menuRow(
            icon: Icons.language_rounded,
            label: c.t('Bahasa', 'Language'),
            onTap: c.toggleLanguage,
            trailing: Text(
              c.isEnglish ? 'EN' : 'ID',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: _accent,
              ),
            ),
          ),
          Divider(height: 1, color: _border),
          _menuRow(
            icon: Icons.dark_mode_outlined,
            label: c.t('Mode Gelap', 'Dark Mode'),
            onTap: c.toggleTheme,
            trailing: Switch(
              value: _dark,
              activeColor: AppColors.primary, // ignore: deprecated_member_use
              onChanged: (_) => c.toggleTheme(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: _sub),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _title,
                ),
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right_rounded, color: _sub, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.roseFg,
          side: BorderSide(color: AppColors.roseFg.withValues(alpha: 0.4)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _confirmLogout,
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: Text(
          c.t('Keluar', 'Logout'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c.t('Keluar dari akun?', 'Log out?')),
        content: Text(c.t(
          'Kamu perlu masuk lagi untuk membuka portal dosen.',
          'You will need to sign in again to open the lecturer portal.',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(c.t('Batal', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.roseFg),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(c.t('Keluar', 'Logout')),
          ),
        ],
      ),
    );
    if (ok == true) c.logout();
  }

  // ───────────────────────── Edit Profil ─────────────────────────
  Future<void> _openEdit() async {
    final name = TextEditingController(text: _name);
    final nidn = TextEditingController(text: LecturerProfileStore.nidn);
    final email = TextEditingController(text: LecturerProfileStore.email);
    final phone = TextEditingController(text: LecturerProfileStore.phone);
    final dept = TextEditingController(text: LecturerProfileStore.department);
    final expertise =
    TextEditingController(text: LecturerProfileStore.expertise);
    final bio = TextEditingController(text: LecturerProfileStore.bio);
    final formKey = GlobalKey<FormState>();
    Uint8List? photo = LecturerProfileStore.photoBytes;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c.t('Edit Profil', 'Edit Profile')),
        content: StatefulBuilder(
          builder: (ctx, setLocal) => SizedBox(
            width: 460,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          _avatar(34, photo),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final b = await _pickImage();
                                    if (b != null) setLocal(() => photo = b);
                                  },
                                  icon: const Icon(Icons.photo_camera_outlined,
                                      size: 18),
                                  label: Text(photo == null
                                      ? c.t('Pilih Foto', 'Choose Photo')
                                      : c.t('Ganti Foto', 'Change Photo')),
                                ),
                                if (photo != null)
                                  TextButton(
                                    onPressed: () => setLocal(() => photo = null),
                                    child: Text(
                                      c.t('Hapus Foto', 'Remove Photo'),
                                      style:
                                      const TextStyle(color: AppColors.roseFg),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _field(
                      name,
                      c.t('Nama Lengkap', 'Full Name'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? c.t('Nama wajib diisi', 'Name is required')
                          : null,
                    ),
                    _field(nidn, 'NIDN'),
                    _field(
                      email,
                      'Email',
                      keyboard: TextInputType.emailAddress,
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return null;
                        return t.contains('@') && t.contains('.')
                            ? null
                            : c.t('Format email tidak valid',
                            'Invalid email format');
                      },
                    ),
                    _field(phone, c.t('No. Telepon', 'Phone'),
                        keyboard: TextInputType.phone),
                    _field(dept, c.t('Program Studi', 'Department')),
                    _field(expertise, c.t('Bidang Keahlian', 'Expertise')),
                    _field(bio, c.t('Tentang Saya', 'About Me'), lines: 3),
                  ],
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(c.t('Batal', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: Text(c.t('Simpan', 'Save')),
          ),
        ],
      ),
    );

    if (saved == true) {
      LecturerProfileStore.nidn = nidn.text.trim();
      LecturerProfileStore.email = email.text.trim();
      LecturerProfileStore.phone = phone.text.trim();
      LecturerProfileStore.department = dept.text.trim();
      LecturerProfileStore.expertise = expertise.text.trim();
      LecturerProfileStore.bio = bio.text.trim();
      LecturerProfileStore.photoBytes = photo;
      c.updateUserName(name.text); // memperbarui nama di sidebar juga
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(c.t('Profil berhasil diperbarui',
                'Profile updated successfully')),
          ),
        );
      }
    }
  }

  Widget _field(
      TextEditingController controller,
      String label, {
        int lines = 1,
        TextInputType? keyboard,
        String? Function(String?)? validator,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        keyboardType: keyboard,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          isDense: true,
        ),
      ),
    );
  }

  // ───────────────────────── Kartu ─────────────────────────
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _border),
      boxShadow: [
        if (!_dark)
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
      ],
    );
  }

  Widget _card({required Widget child, required EdgeInsets padding}) {
    return Container(
      padding: padding,
      decoration: _cardDecoration(),
      // Material transparan agar efek sentuh InkWell tetap terlihat.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}