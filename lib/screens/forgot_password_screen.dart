import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../state/techfiy_controller.dart';
import '../theme/app_theme.dart';

// Isi 3 kredensial dari dashboard emailjs.com agar OTP masuk ke email pengguna
const String _emailJsServiceId = 'YOUR_SERVICE_ID';
const String _emailJsTemplateId = 'YOUR_TEMPLATE_ID';
const String _emailJsPublicKey = 'YOUR_PUBLIC_KEY';

class ForgotPasswordScreen extends StatefulWidget {
  final TechfiyController controller;
  final String? initialEmail;

  const ForgotPasswordScreen({
    super.key,
    required this.controller,
    this.initialEmail,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // 0 = Input Email, 1 = Verifikasi OTP 6 Digit, 2 = Buat Kata Sandi Baru
  int _step = 0;

  late final TextEditingController _emailController;
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  bool _obscureNewPass = true;
  bool _obscureConfirmPass = true;
  bool _isSubmitting = false;

  String _generatedOtp = '';
  DateTime? _otpExpiresAt;
  int _resendSeconds = 60;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  String _generateRandomOtp() {
    final rand = Random.secure();
    return (100000 + rand.nextInt(900000)).toString();
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFFDC2626),
        content: Text(
          message,
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        content: Text(
          message,
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Future<void> _sendOtpCode(bool isEn) async {
    if (_isSubmitting) return;

    final email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      _showError(
        isEn
            ? 'Please enter a valid registered email address.'
            : 'Masukkan alamat email terdaftar yang valid.',
      );
      return;
    }

    if (_emailJsServiceId == 'YOUR_SERVICE_ID' ||
        _emailJsTemplateId == 'YOUR_TEMPLATE_ID' ||
        _emailJsPublicKey == 'YOUR_PUBLIC_KEY') {
      _showError(
        isEn
            ? 'EmailJS keys are not configured yet in forgot_password_screen.dart.'
            : 'Kunci EmailJS belum diisi di forgot_password_screen.dart.',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final otp = _generateRandomOtp();
      final expiresAt = DateTime.now().add(const Duration(minutes: 5));

      // Simpan sesi OTP ke Firestore
      await FirebaseFirestore.instance
          .collection('otp_verifications')
          .doc(email)
          .set({
            'email': email,
            'otp': otp,
            'verified': false,
            'expiresAt': Timestamp.fromDate(expiresAt),
            'createdAt': FieldValue.serverTimestamp(),
          });

      // Kirim kode OTP ke email pengguna melalui EmailJS REST API
      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': _emailJsServiceId,
          'template_id': _emailJsTemplateId,
          'user_id': _emailJsPublicKey,
          'template_params': {
            'to_email': email,
            'otp_code': otp,
            'app_name': 'Techify',
          },
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('EmailJS (${response.statusCode}): ${response.body}');
      }

      for (final c in _otpControllers) {
        c.clear();
      }

      if (!mounted) return;
      setState(() {
        _generatedOtp = otp;
        _otpExpiresAt = expiresAt;
        _step = 1;
      });

      _startResendCountdown();

      _showSuccess(
        isEn
            ? '6-digit verification code sent to $email. Check your inbox or spam folder.'
            : 'Kode verifikasi 6 digit telah dikirim ke $email. Cek kotak masuk atau folder spam.',
      );

      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) {
          _otpFocusNodes.first.requestFocus();
        }
      });
    } catch (e) {
      if (!mounted) return;
      _showError(
        isEn ? 'Failed to send OTP email: $e' : 'Gagal mengirim email OTP: $e',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _verifyOtpCode(bool isEn) async {
    if (_isSubmitting) return;

    final enteredOtp = _otpControllers.map((c) => c.text.trim()).join();
    if (enteredOtp.length < 6) {
      _showError(
        isEn
            ? 'Please enter all 6 digits of the OTP code.'
            : 'Masukkan lengkap 6 digit kode OTP.',
      );
      return;
    }

    if (_otpExpiresAt != null && DateTime.now().isAfter(_otpExpiresAt!)) {
      _showError(
        isEn
            ? 'OTP code has expired. Please request a new code.'
            : 'Kode OTP sudah kedaluwarsa. Silakan kirim ulang kode baru.',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final email = _emailController.text.trim().toLowerCase();
      final docRef = FirebaseFirestore.instance
          .collection('otp_verifications')
          .doc(email);
      final snap = await docRef.get();

      final serverOtp = snap.data()?['otp']?.toString() ?? _generatedOtp;
      final expiryTimestamp = snap.data()?['expiresAt'] as Timestamp?;
      if (expiryTimestamp != null &&
          DateTime.now().isAfter(expiryTimestamp.toDate())) {
        if (!mounted) return;
        _showError(
          isEn
              ? 'OTP code has expired. Please request a new code.'
              : 'Kode OTP sudah kedaluwarsa. Silakan kirim ulang kode baru.',
        );
        return;
      }

      if (enteredOtp != serverOtp) {
        if (!mounted) return;
        _showError(
          isEn
              ? 'Invalid OTP code. Please check your email again.'
              : 'Kode OTP tidak sesuai. Periksa kembali email Anda.',
        );
        return;
      }

      await docRef.update({
        'verified': true,
        'verifiedAt': FieldValue.serverTimestamp(),
      });

      _resendTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _step = 2;
      });
    } catch (e) {
      if (!mounted) return;
      _showError(
        isEn ? 'Failed to verify OTP: $e' : 'Gagal memverifikasi OTP: $e',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _saveNewPassword(bool isEn) async {
    if (_isSubmitting) return;

    final newPass = _newPassController.text;
    final confirmPass = _confirmPassController.text;

    if (newPass.length < 6) {
      _showError(
        isEn
            ? 'New password must be at least 6 characters.'
            : 'Kata sandi baru minimal harus 6 karakter.',
      );
      return;
    }

    if (newPass != confirmPass) {
      _showError(
        isEn
            ? 'Password confirmation does not match.'
            : 'Konfirmasi kata sandi tidak cocok.',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final email = _emailController.text.trim().toLowerCase();

      // Catat status verifikasi & kirim tautan konfirmasi resmi Firebase Auth
      await FirebaseFirestore.instance
          .collection('otp_verifications')
          .doc(email)
          .set({
            'email': email,
            'verified': true,
            'passwordResetRequestedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      await widget.controller.sendPasswordReset(email);

      if (!mounted) return;
      Navigator.of(context).pop(email);
    } catch (e) {
      if (!mounted) return;
      _showError(
        isEn
            ? 'Failed to process password reset: $e'
            : 'Gagal memproses pengaturan ulang kata sandi: $e',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 600;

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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 24,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: EdgeInsets.all(isMobile ? 20 : 28),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: borderColor),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(0xFF0F172A)
                                .withValues(alpha: 0.04),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Material(
                          color: isDark
                              ? AppColors.darkSurfaceElevated
                              : const Color(0xFFF8FAFC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: borderColor),
                          ),
                          child: InkWell(
                            onTap: () {
                              if (_step > 0) {
                                setState(() => _step--);
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                                color: titleColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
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
                        const SizedBox(width: 8),
                        Text(
                          'Techify',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        _StepBarSegment(active: _step >= 0),
                        const SizedBox(width: 6),
                        _StepBarSegment(active: _step >= 1),
                        const SizedBox(width: 6),
                        _StepBarSegment(active: _step >= 2),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_step == 0)
                      _buildEmailStep(
                        isEn: isEn,
                        isDark: isDark,
                        borderColor: borderColor,
                        titleColor: titleColor,
                        subColor: subColor,
                      )
                    else if (_step == 1)
                      _buildOtpStep(
                        isEn: isEn,
                        isDark: isDark,
                        borderColor: borderColor,
                        titleColor: titleColor,
                        subColor: subColor,
                      )
                    else
                      _buildNewPasswordStep(
                        isEn: isEn,
                        isDark: isDark,
                        borderColor: borderColor,
                        titleColor: titleColor,
                        subColor: subColor,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailStep({
    required bool isEn,
    required bool isDark,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEn ? 'Forgot Password?' : 'Lupa Kata Sandi?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isEn
              ? 'Enter your registered email address. We will send a 6-digit OTP verification code directly to your inbox.'
              : 'Masukkan alamat email yang terdaftar. Kami akan mengirimkan kode verifikasi OTP 6 digit langsung ke kotak masuk Anda.',
          style: GoogleFonts.dmSans(fontSize: 13, height: 1.5, color: subColor),
        ),
        const SizedBox(height: 20),
        Text(
          isEn ? 'Registered Email' : 'Email Terdaftar',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
          decoration: InputDecoration(
            hintText: '25050974149@mhs.unesa.ac.id',
            hintStyle: GoogleFonts.dmSans(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            prefixIcon: const Icon(Icons.mail_outline_rounded, size: 19),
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
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : () => _sendOtpCode(isEn),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isEn ? 'Send Verification Code' : 'Kirim Kode Verifikasi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              isEn ? 'Back to Login' : 'Kembali ke Halaman Masuk',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep({
    required bool isEn,
    required bool isDark,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final email = _emailController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEn ? 'Enter OTP Code' : 'Masukkan Kode OTP',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: GoogleFonts.dmSans(
              fontSize: 13,
              height: 1.5,
              color: subColor,
            ),
            children: [
              TextSpan(
                text: isEn
                    ? 'We have sent a 6-digit verification code to '
                    : 'Kami telah mengirimkan kode verifikasi 6 digit ke ',
              ),
              TextSpan(
                text: email,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              TextSpan(
                text: isEn
                    ? ' (valid for 5 minutes).'
                    : ' (berlaku selama 5 menit).',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            return SizedBox(
              width: 44,
              height: 52,
              child: TextField(
                controller: _otpControllers[index],
                focusNode: _otpFocusNodes[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurfaceElevated
                      : Colors.white,
                  contentPadding: EdgeInsets.zero,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.6,
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value.isNotEmpty && index < 5) {
                    _otpFocusNodes[index + 1].requestFocus();
                  } else if (value.isEmpty && index > 0) {
                    _otpFocusNodes[index - 1].requestFocus();
                  }
                },
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isEn ? 'Didn\'t receive the code? ' : 'Belum menerima kode? ',
              style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
            ),
            if (_resendSeconds > 0)
              Text(
                '00:${_resendSeconds.toString().padLeft(2, '0')}',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              )
            else
              InkWell(
                onTap: () => _sendOtpCode(isEn),
                child: Text(
                  isEn ? 'Resend OTP' : 'Kirim Ulang',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : () => _verifyOtpCode(isEn),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isEn ? 'Verify Code' : 'Verifikasi Kode',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewPasswordStep({
    required bool isEn,
    required bool isDark,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEn ? 'Create New Password' : 'Buat Kata Sandi Baru',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isEn
              ? 'OTP verified. Enter your new password (minimum 6 characters), then confirm via the link sent to your email.'
              : 'Kode OTP terverifikasi. Masukkan kata sandi baru (minimal 6 karakter), lalu klik tautan konfirmasi di email Anda untuk mengaktifkannya.',
          style: GoogleFonts.dmSans(fontSize: 13, height: 1.5, color: subColor),
        ),
        const SizedBox(height: 18),
        Text(
          isEn ? 'New Password' : 'Kata Sandi Baru',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _newPassController,
          obscureText: _obscureNewPass,
          style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
          decoration: InputDecoration(
            hintText: isEn ? 'Minimum 6 characters' : 'Minimal 6 karakter',
            hintStyle: GoogleFonts.dmSans(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscureNewPass = !_obscureNewPass),
              icon: Icon(
                _obscureNewPass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: subColor,
              ),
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
        const SizedBox(height: 14),
        Text(
          isEn ? 'Confirm New Password' : 'Konfirmasi Kata Sandi Baru',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _confirmPassController,
          obscureText: _obscureConfirmPass,
          style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
          decoration: InputDecoration(
            hintText: isEn
                ? 'Re-enter your new password'
                : 'Masukkan ulang kata sandi baru',
            hintStyle: GoogleFonts.dmSans(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            prefixIcon: const Icon(Icons.lock_reset_rounded, size: 19),
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscureConfirmPass = !_obscureConfirmPass),
              icon: Icon(
                _obscureConfirmPass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: subColor,
              ),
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
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : () => _saveNewPassword(isEn),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isEn ? 'Save New Password' : 'Simpan Kata Sandi Baru',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _StepBarSegment extends StatelessWidget {
  final bool active;

  const _StepBarSegment({required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 4,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
