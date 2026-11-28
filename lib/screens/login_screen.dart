import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'forgot_password_screen.dart';
import '../models/user_profile.dart';
import '../state/techfiy_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/techfiy_logo_mark.dart';

class LoginScreen extends StatefulWidget {
  final TechfiyController controller;

  const LoginScreen({super.key, required this.controller});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  AppRole _selectedRole = AppRole.mahasiswa;
  String? _errorMessage;
  String? _infoMessage;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _identityNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _showPolicyDialog(
        title: widget.controller.t('Syarat & Ketentuan', 'Terms & Conditions'),
        content: widget.controller.t(
          'Dengan menggunakan platform pembelajaran Techify, pengguna setuju untuk menjaga kerahasiaan akun, mengikuti evaluasi secara jujur, dan menggunakan materi perkuliahan sesuai ketentuan akademik.',
          'By using the Techify learning platform, users agree to maintain account confidentiality, complete assessments honestly, and use course materials in accordance with academic rules.',
        ),
      );
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _showPolicyDialog(
        title: widget.controller.t('Kebijakan Privasi', 'Privacy Policy'),
        content: widget.controller.t(
          'Data identitas (NIM/NIDN), progres belajar, skor kuis, dan riwayat aktivitas disimpan untuk keperluan pemantauan pembelajaran di dalam aplikasi Techify.',
          'Identity data (NIM/NIDN), learning progress, quiz scores, and activity history are stored to support learning tracking inside the Techify app.',
        ),
      );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _identityNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _showPolicyDialog({required String title, required String content}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          content,
          style: GoogleFonts.dmSans(
            fontSize: 13.5,
            height: 1.5,
            color: const Color(0xFF475569),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              widget.controller.t('Tutup', 'Close'),
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _switchMode(bool isRegister) {
    setState(() {
      _isRegisterMode = isRegister;
      _errorMessage = null;
      _infoMessage = null;
    });
  }

  String _extractNameFromEmail(String email) {
    final localPart = email.split('@').first.trim();
    if (localPart.isEmpty || localPart.toLowerCase().contains('alimiana')) {
      return '';
    }
    final words = localPart
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .toList();
    return words.join(' ');
  }

  Future<void> _openForgotPassword() async {
    final c = widget.controller;
    final updatedEmail = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ForgotPasswordScreen(
          controller: c,
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );

    if (!mounted) return;
    if (updatedEmail != null && updatedEmail.isNotEmpty) {
      setState(() {
        _isRegisterMode = false;
        _emailController.text = updatedEmail;
        _passwordController.clear();
        _errorMessage = null;
        _infoMessage = c.t(
          'Kata sandi berhasil diperbarui. Silakan masuk dengan kata sandi baru Anda.',
          'Password updated successfully. Please sign in with your new password.',
        );
      });
    }
  }

  void _handleSubmit() {
    final c = widget.controller;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final identityNumber = _identityNumberController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (_isRegisterMode) {
      if (name.isEmpty) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Nama lengkap wajib diisi.',
            'Full name is required.',
          );
        });
        return;
      }
      if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Masukkan alamat email yang valid.',
            'Please enter a valid email address.',
          );
        });
        return;
      }
      if (identityNumber.isEmpty) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Nomor identitas wajib diisi.',
            'Identity number is required.',
          );
        });
        return;
      }
      if (password.length < 6) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Kata sandi minimal 6 karakter.',
            'Password must be at least 6 characters.',
          );
        });
        return;
      }
      if (password != confirmPassword) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Konfirmasi kata sandi tidak cocok.',
            'Password confirmation does not match.',
          );
        });
        return;
      }
      if (!_agreedToTerms) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Harap setujui Syarat & Ketentuan terlebih dahulu.',
            'Please agree to the Terms & Conditions first.',
          );
        });
        return;
      }

      LocalAuthCredentialsStore.registerAccount(
        email: email,
        password: password,
        role: _selectedRole,
        name: name,
      );

      setState(() {
        _errorMessage = null;
        _infoMessage = null;
      });
      c.login(role: _selectedRole, name: name, isRegister: true);
    } else {
      if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Masukkan alamat email yang valid.',
            'Please enter a valid email address.',
          );
        });
        return;
      }
      if (password.isEmpty) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Kata sandi wajib diisi.',
            'Password is required.',
          );
        });
        return;
      }
      if (password.length < 6) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Kata sandi minimal 6 karakter.',
            'Password must be at least 6 characters.',
          );
        });
        return;
      }

      final storedAccount = LocalAuthCredentialsStore.findAccount(email);
      if (storedAccount != null && storedAccount.password != password) {
        setState(() {
          _infoMessage = null;
          _errorMessage = c.t(
            'Kata sandi salah. Periksa kembali atau klik "Lupa kata sandi?".',
            'Incorrect password. Please try again or click "Forgot password?".',
          );
        });
        return;
      }

      final resolvedRole = storedAccount?.role ?? AppRole.mahasiswa;
      final resolvedName =
          (storedAccount != null && storedAccount.name.isNotEmpty)
          ? storedAccount.name
          : _extractNameFromEmail(email);

      setState(() {
        _errorMessage = null;
        _infoMessage = null;
      });
      c.login(role: resolvedRole, name: resolvedName, isRegister: false);
    }
  }

  void _handleGoogleLogin() {
    setState(() {
      _errorMessage = null;
      _infoMessage = null;
    });
    widget.controller.login(
      role: _isRegisterMode ? _selectedRole : AppRole.mahasiswa,
      name: '',
      isRegister: false,
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1E293B),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.dmSans(
        fontSize: 13.5,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 19, color: const Color(0xFF94A3B8))
          : null,
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _buildIdentityTypeField(bool isEn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(isEn ? 'Identity type' : 'Jenis identitas'),
        DropdownButtonFormField<AppRole>(
          initialValue: _selectedRole,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF1E293B),
          ),
          decoration: _inputDecoration(hint: 'NIM · Mahasiswa'),
          items: [
            DropdownMenuItem(
              value: AppRole.mahasiswa,
              child: Text(
                isEn ? 'NIM · Student' : 'NIM · Mahasiswa',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            DropdownMenuItem(
              value: AppRole.dosen,
              child: Text(
                isEn ? 'NIDN · Lecturer' : 'NIDN · Dosen',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
          onChanged: (role) {
            if (role != null) {
              setState(() => _selectedRole = role);
            }
          },
        ),
      ],
    );
  }

  Widget _buildIdentityNumberField(bool isEn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(isEn ? 'Identity number' : 'Nomor identitas'),
        TextField(
          controller: _identityNumberController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: _inputDecoration(
            hint: _selectedRole == AppRole.mahasiswa
                ? (isEn ? 'Example: 23051204018' : 'Contoh: 23051204018')
                : (isEn ? 'Example: 0014088902' : 'Contoh: 0014088902'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isEn = c.isEnglish;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    const double maxFormWidth = 470;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: isMobile ? -40 : -35,
                    right: isMobile ? -35 : -25,
                    child: Container(
                      width: isMobile ? 200 : 240,
                      height: isMobile ? 200 : 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: isMobile ? -5 : 10,
                    right: isMobile ? 5 : 22,
                    child: Container(
                      width: isMobile ? 120 : 145,
                      height: isMobile ? 120 : 145,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: maxFormWidth),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 20 : 0,
                          isMobile ? 18 : 26,
                          isMobile ? 20 : 0,
                          isMobile ? 26 : 32,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const BrandLogo(
                                  size: BrandLogoSize.md,
                                  inverted: true,
                                ),
                                InkWell(
                                  onTap: c.toggleLanguage,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.10,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.25,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.language_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          isEn ? 'EN' : 'ID',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: isMobile ? 22 : 26),
                            Text(
                              isEn ? 'Master IT materials' : 'Kuasai materi IT',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: isMobile ? 24 : 26,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isEn
                                  ? 'Learn with clearer direction. Progress and quizzes saved automatically.'
                                  : 'Belajar lebih terarah. Progres dan kuis tersimpan otomatis.',
                              style: GoogleFonts.dmSans(
                                fontSize: 13.5,
                                height: 1.45,
                                color: Colors.white.withValues(alpha: 0.9),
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
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.bgCanvas,
                  borderRadius: isMobile
                      ? const BorderRadius.vertical(top: Radius.circular(28))
                      : BorderRadius.zero,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: maxFormWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isMobile ? 16 : 0,
                        isMobile ? 20 : 32,
                        isMobile ? 16 : 0,
                        isMobile ? 28 : 40,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(isMobile ? 20 : 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0F172A)
                                      .withValues(alpha: 0.03),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _AuthTabButton(
                                          label: isEn ? 'Sign In' : 'Masuk',
                                          isActive: !_isRegisterMode,
                                          onTap: () => _switchMode(false),
                                        ),
                                      ),
                                      Expanded(
                                        child: _AuthTabButton(
                                          label: isEn ? 'Sign Up' : 'Daftar',
                                          isActive: _isRegisterMode,
                                          onTap: () => _switchMode(true),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                if (_infoMessage != null) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0FDFA),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: const Color(0xFF99F6E4),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.check_circle_outline_rounded,
                                          size: 17,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _infoMessage!,
                                            style: GoogleFonts.dmSans(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF0F766E),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                if (_errorMessage != null) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF2F2),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: const Color(0xFFFECACA),
                                      ),
                                    ),
                                    child: Text(
                                      _errorMessage!,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFFDC2626),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                if (_isRegisterMode) ...[
                                  _fieldLabel(
                                    isEn ? 'Full name' : 'Nama lengkap',
                                  ),
                                  TextField(
                                    controller: _nameController,
                                    textInputAction: TextInputAction.next,
                                    decoration: _inputDecoration(
                                      hint: isEn ? 'Your name' : 'Nama kamu',
                                      prefixIcon: Icons.person_outline_rounded,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                _fieldLabel('Email'),
                                TextField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: _inputDecoration(
                                    hint: 'nama@gmail.com',
                                    prefixIcon: Icons.mail_outline_rounded,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (_isRegisterMode) ...[
                                  if (isMobile) ...[
                                    _buildIdentityTypeField(isEn),
                                    const SizedBox(height: 16),
                                    _buildIdentityNumberField(isEn),
                                  ] else
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _buildIdentityTypeField(isEn),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _buildIdentityNumberField(
                                            isEn,
                                          ),
                                        ),
                                      ],
                                    ),
                                  const SizedBox(height: 16),
                                ],
                                _fieldLabel(isEn ? 'Password' : 'Kata sandi'),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: _isRegisterMode
                                      ? TextInputAction.next
                                      : TextInputAction.done,
                                  onSubmitted: (_) {
                                    if (!_isRegisterMode) _handleSubmit();
                                  },
                                  decoration: _inputDecoration(
                                    hint: isEn
                                        ? 'Enter password'
                                        : 'Masukkan kata sandi',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 19,
                                        color: const Color(0xFF64748B),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                if (!_isRegisterMode) ...[
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _openForgotPassword,
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        isEn
                                            ? 'Forgot password?'
                                            : 'Lupa kata sandi?',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                if (_isRegisterMode) ...[
                                  const SizedBox(height: 16),
                                  _fieldLabel(
                                    isEn
                                        ? 'Confirm password'
                                        : 'Konfirmasi kata sandi',
                                  ),
                                  TextField(
                                    controller: _confirmPasswordController,
                                    obscureText: _obscureConfirmPassword,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _handleSubmit(),
                                    decoration: _inputDecoration(
                                      hint: isEn
                                          ? 'Re-enter password'
                                          : 'Ulangi kata sandi',
                                      prefixIcon: Icons.verified_user_outlined,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscureConfirmPassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          size: 19,
                                          color: const Color(0xFF64748B),
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscureConfirmPassword =
                                                !_obscureConfirmPassword;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: Checkbox(
                                          value: _agreedToTerms,
                                          activeColor: AppColors.primary,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFF94A3B8),
                                            width: 1.4,
                                          ),
                                          onChanged: (val) {
                                            setState(() {
                                              _agreedToTerms = val ?? false;
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            style: GoogleFonts.dmSans(
                                              fontSize: 12.5,
                                              height: 1.45,
                                              color: const Color(0xFF475569),
                                            ),
                                            children: [
                                              TextSpan(
                                                text: isEn
                                                    ? 'I agree to the '
                                                    : 'Saya menyetujui ',
                                              ),
                                              TextSpan(
                                                text: isEn
                                                    ? 'Terms & Conditions'
                                                    : 'Syarat & Ketentuan',
                                                recognizer: _termsRecognizer,
                                                style: const TextStyle(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              TextSpan(
                                                text: isEn ? ' and ' : ' dan ',
                                              ),
                                              TextSpan(
                                                text: isEn
                                                    ? 'Privacy Policy'
                                                    : 'Kebijakan Privasi',
                                                recognizer: _privacyRecognizer,
                                                style: const TextStyle(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const TextSpan(text: '.'),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 20),
                                SizedBox(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: _handleSubmit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      _isRegisterMode
                                          ? (isEn
                                                ? 'Create Account'
                                                : 'Buat Akun')
                                          : (isEn ? 'Sign In' : 'Masuk'),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Divider(color: Color(0xFFE2E8F0)),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        isEn ? 'or' : 'atau',
                                        style: GoogleFonts.dmSans(
                                          fontSize: 12,
                                          color: const Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ),
                                    const Expanded(
                                      child: Divider(color: Color(0xFFE2E8F0)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 46,
                                  child: OutlinedButton.icon(
                                    onPressed: _handleGoogleLogin,
                                    icon: const Icon(
                                      Icons.g_mobiledata_rounded,
                                      size: 24,
                                      color: Color(0xFF0F172A),
                                    ),
                                    label: Text(
                                      isEn
                                          ? 'Continue with Google'
                                          : 'Lanjutkan dengan Google',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFE2E8F0),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthTabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _AuthTabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}
