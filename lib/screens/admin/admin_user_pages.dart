import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import 'admin_course_form_page.dart';

typedef UserJsonMap = Map<String, dynamic>;
typedef UserQuerySnapshot = QuerySnapshot<UserJsonMap>;

const List<String> _kCourseDays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
];

// =============================================================================
// HALAMAN 1: TAMBAH AKUN & ROLE PENGGUNA BARU (+ MATA KULIAH & JADWAL JIKA DOSEN)
// =============================================================================
class AdminAddUserPage extends StatefulWidget {
  final TechfiyController controller;
  final FirebaseFirestore db;

  const AdminAddUserPage({
    super.key,
    required this.controller,
    required this.db,
  });

  @override
  State<AdminAddUserPage> createState() => _AdminAddUserPageState();
}

class _AdminAddUserPageState extends State<AdminAddUserPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _idNumCtrl = TextEditingController();

  final _courseCodeCtrl = TextEditingController();
  final _courseNameCtrl = TextEditingController();
  final _courseSksCtrl = TextEditingController(text: '3');
  final _courseTimeCtrl = TextEditingController(text: '08:00 - 10:30');
  final _courseRoomCtrl = TextEditingController();
  int _courseSemester = 2;
  String _courseDay = 'Senin';

  String _selectedRole = 'dosen';
  bool _isSaving = false;
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _idNumCtrl.dispose();
    _courseCodeCtrl.dispose();
    _courseNameCtrl.dispose();
    _courseSksCtrl.dispose();
    _courseTimeCtrl.dispose();
    _courseRoomCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveUser() async {
    final isEn = widget.controller.isEnglish;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim().toLowerCase();
    final idNum = _idNumCtrl.text.trim();
    final courseCode = _courseCodeCtrl.text.trim().toUpperCase();
    final courseName = _courseNameCtrl.text.trim();
    final courseSks = int.tryParse(_courseSksCtrl.text.trim()) ?? 3;
    final courseTime = _courseTimeCtrl.text.trim();
    final courseRoom = _courseRoomCtrl.text.trim();

    if (name.isEmpty || email.isEmpty || !email.contains('@')) {
      setState(() {
        _errorMsg = isEn
            ? 'Please fill in a valid full name and email address.'
            : 'Nama lengkap dan alamat email valid wajib diisi.';
      });
      return;
    }

    if (_selectedRole == 'dosen' &&
        ((courseCode.isNotEmpty && courseName.isEmpty) ||
            (courseCode.isEmpty && courseName.isNotEmpty))) {
      setState(() {
        _errorMsg = isEn
            ? 'Please fill in both Course Code and Course Name.'
            : 'Lengkapi Kode MK dan Nama Mata Kuliah sekaligus.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMsg = null;
    });

    try {
      await widget.db.collection('users').doc(email).set({
        'name': name,
        'email': email,
        'identityNumber': idNum,
        'role': _selectedRole,
        'xp': 0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (_selectedRole == 'dosen' &&
          courseCode.isNotEmpty &&
          courseName.isNotEmpty) {
        await widget.db.collection('courses').add({
          'code': courseCode,
          'title': courseName,
          'sks': courseSks,
          'semester': _courseSemester,
          'day': _courseDay,
          'timeRange': courseTime.isNotEmpty ? courseTime : '08:00 - 10:30',
          'room': courseRoom.isNotEmpty ? courseRoom : 'Ruang Kuliah',
          'description': '',
          'lecturerEmail': email,
          'lecturerName': name,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            widget.controller.t(
              'Akun pengguna berhasil didaftarkan.',
              'User account pre-registered successfully.',
            ),
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMsg = 'Gagal menyimpan akun: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);
    final fillBg = isDark
        ? AppColors.darkSurfaceElevated
        : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
        title: Text(
          isEn ? 'Pre-register User & Role' : 'Daftarkan Akun & Role Baru',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primary.withValues(alpha: 0.14)
                          : const Color(0xFFF0FDFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? AppColors.primary.withValues(alpha: 0.35)
                            : const Color(0xFF99F6E4),
                      ),
                    ),
                    child: Text(
                      isEn
                          ? 'Register an email and role here first. When the user signs up or signs in with Google using this email, their role will be applied automatically.'
                          : 'Daftarkan email dan hak akses terlebih dahulu. Saat pengguna tersebut mendaftar atau masuk dengan Google memakai email ini, role akan otomatis aktif.',
                      style: GoogleFonts.dmSans(
                        fontSize: 12.5,
                        height: 1.45,
                        color: isDark
                            ? const Color(0xFF99F6E4)
                            : const Color(0xFF0F766E),
                      ),
                    ),
                  ),
                  if (_errorMsg != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        _errorMsg!,
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    isEn ? 'Full Name' : 'Nama Lengkap',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameCtrl,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Dr. Andi Saputra',
                      hintStyle: GoogleFonts.dmSans(
                        fontSize: 13.5,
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
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Login Email' : 'Alamat Email Login',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Contoh: andisaputra@dsn.unesa.ac.id',
                      hintStyle: GoogleFonts.dmSans(
                        fontSize: 13.5,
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Role' : 'Hak Akses (Role)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedRole,
                              dropdownColor: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : Colors.white,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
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
                              items: const [
                                DropdownMenuItem(
                                  value: 'dosen',
                                  child: Text('Dosen'),
                                ),
                                DropdownMenuItem(
                                  value: 'mahasiswa',
                                  child: Text('Mahasiswa'),
                                ),
                                DropdownMenuItem(
                                  value: 'admin',
                                  child: Text('Admin'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedRole = v);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NIM / NIDN / ID',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _idNumCtrl,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: titleColor,
                              ),
                              decoration: InputDecoration(
                                hintText: '0014088501',
                                hintStyle: GoogleFonts.dmSans(
                                  fontSize: 13.5,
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
                    ],
                  ),
                  if (_selectedRole == 'dosen') ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: fillBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn
                                ? 'Assigned Course & Schedule (Optional)'
                                : 'Mata Kuliah & Jadwal yang Diampu (Opsional)',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _courseCodeCtrl,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: isEn ? 'Course Code' : 'Kode MK',
                                    hintText: 'PTI-201',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _courseSksCtrl,
                                  keyboardType: TextInputType.number,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'SKS',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  initialValue: _courseSemester,
                                  dropdownColor: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : Colors.white,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'Sem',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                  items: List.generate(
                                    8,
                                    (i) => DropdownMenuItem(
                                      value: i + 1,
                                      child: Text('${i + 1}'),
                                    ),
                                  ),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _courseSemester = v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _courseNameCtrl,
                            style: GoogleFonts.dmSans(
                              fontSize: 13.5,
                              color: titleColor,
                            ),
                            decoration: InputDecoration(
                              labelText: isEn
                                  ? 'Course Name'
                                  : 'Nama Mata Kuliah',
                              hintText: 'Pemrograman Berorientasi Objek',
                              filled: true,
                              fillColor: surfaceColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: borderColor),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: DropdownButtonFormField<String>(
                                  initialValue: _courseDay,
                                  dropdownColor: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : Colors.white,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: isEn ? 'Day' : 'Hari',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                  items: _kCourseDays
                                      .map(
                                        (d) => DropdownMenuItem(
                                          value: d,
                                          child: Text(d),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _courseDay = v);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _courseTimeCtrl,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: isEn ? 'Time' : 'Jam Kuliah',
                                    hintText: '08:00 - 10:30',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _courseRoomCtrl,
                            style: GoogleFonts.dmSans(
                              fontSize: 13.5,
                              color: titleColor,
                            ),
                            decoration: InputDecoration(
                              labelText: isEn ? 'Room' : 'Ruangan',
                              hintText: 'Lab Komputer A2 • Gedung Tekno',
                              filled: true,
                              fillColor: surfaceColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: borderColor),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveUser,
                      icon: const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 18,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      label: Text(
                        _isSaving
                            ? (isEn ? 'Saving...' : 'Menyimpan...')
                            : (isEn
                                  ? 'Save User Account'
                                  : 'Simpan Akun Pengguna'),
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
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// HALAMAN 2: DETAIL & EDIT PENGGUNA (+ INPUT KODE, NAMA MK & JADWAL JIKA DOSEN)
// =============================================================================
class AdminEditUserPage extends StatefulWidget {
  final TechfiyController controller;
  final FirebaseFirestore db;
  final String docId;
  final UserJsonMap userData;

  const AdminEditUserPage({
    super.key,
    required this.controller,
    required this.db,
    required this.docId,
    required this.userData,
  });

  @override
  State<AdminEditUserPage> createState() => _AdminEditUserPageState();
}

class _AdminEditUserPageState extends State<AdminEditUserPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _idNumCtrl;

  final _newCodeCtrl = TextEditingController();
  final _newTitleCtrl = TextEditingController();
  final _newSksCtrl = TextEditingController(text: '3');
  final _newTimeCtrl = TextEditingController(text: '08:00 - 10:30');
  final _newRoomCtrl = TextEditingController();
  int _newSemester = 2;
  String _newDay = 'Senin';
  bool _isAddingCourse = false;
  String? _courseFeedbackError;

  late String _role;
  late bool _isActive;
  late int _xp;
  bool _isSaving = false;
  String? _errorMsg;

  String get _email => (widget.userData['email'] ?? widget.docId)
      .toString()
      .trim()
      .toLowerCase();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
      text: (widget.userData['name'] ?? '').toString(),
    );
    _idNumCtrl = TextEditingController(
      text: (widget.userData['identityNumber'] ?? '').toString(),
    );
    final rawRole = (widget.userData['role'] ?? 'mahasiswa').toString();
    _role = ['mahasiswa', 'dosen', 'admin'].contains(rawRole)
        ? rawRole
        : 'mahasiswa';
    _isActive = widget.userData['isActive'] != false;
    _xp = (widget.userData['xp'] as num?)?.toInt() ?? 0;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idNumCtrl.dispose();
    _newCodeCtrl.dispose();
    _newTitleCtrl.dispose();
    _newSksCtrl.dispose();
    _newTimeCtrl.dispose();
    _newRoomCtrl.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red.shade700,
        content: Text(message),
      ),
    );
  }

  Future<void> _addInlineCourse() async {
    final isEn = widget.controller.isEnglish;
    final code = _newCodeCtrl.text.trim().toUpperCase();
    final title = _newTitleCtrl.text.trim();
    final sks = int.tryParse(_newSksCtrl.text.trim()) ?? 3;
    final timeRange = _newTimeCtrl.text.trim();
    final room = _newRoomCtrl.text.trim();

    if (code.isEmpty || title.isEmpty) {
      final msg = isEn
          ? 'Please enter both Course Code and Course Name.'
          : 'Kode MK dan Nama Mata Kuliah wajib diisi.';
      setState(() => _courseFeedbackError = msg);
      _showErrorSnackBar(msg);
      return;
    }

    final lecturerName = _nameCtrl.text.trim().isNotEmpty
        ? _nameCtrl.text.trim()
        : _email;

    setState(() {
      _isAddingCourse = true;
      _courseFeedbackError = null;
      _errorMsg = null;
    });

    try {
      await widget.db.collection('users').doc(widget.docId).set({
        'name': lecturerName,
        'email': _email,
        'identityNumber': _idNumCtrl.text.trim(),
        'role': 'dosen',
        'isActive': _isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await widget.db.collection('courses').add({
        'code': code,
        'title': title,
        'sks': sks,
        'semester': _newSemester,
        'day': _newDay,
        'timeRange': timeRange.isNotEmpty ? timeRange : '08:00 - 10:30',
        'room': room.isNotEmpty ? room : 'Ruang Kuliah',
        'description': '',
        'lecturerEmail': _email,
        'lecturerName': lecturerName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      _newCodeCtrl.clear();
      _newTitleCtrl.clear();
      _newRoomCtrl.clear();
      setState(() => _isAddingCourse = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            widget.controller.t(
              'Mata kuliah $code & jadwal berhasil tersimpan.',
              'Course $code & schedule saved.',
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final errMsg = 'Gagal menyimpan mata kuliah ke Firestore: $e';
      setState(() {
        _isAddingCourse = false;
        _courseFeedbackError = errMsg;
      });
      _showErrorSnackBar(errMsg);
    }
  }

  Future<void> _openEditCoursePage(
    String courseDocId,
    UserJsonMap existingCourse,
  ) async {
    final lecturerName = _nameCtrl.text.trim().isNotEmpty
        ? _nameCtrl.text.trim()
        : _email;

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminCourseFormPage(
          controller: widget.controller,
          db: widget.db,
          docId: courseDocId,
          existingData: existingCourse,
          dosenList: [
            {'email': _email, 'name': lecturerName},
          ],
        ),
      ),
    );
  }

  Future<void> _saveChanges() async {
    final isEn = widget.controller.isEnglish;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorMsg = isEn
            ? 'Full name cannot be empty.'
            : 'Nama lengkap tidak boleh kosong.';
      });
      return;
    }

    final pendingCode = _newCodeCtrl.text.trim().toUpperCase();
    final pendingTitle = _newTitleCtrl.text.trim();
    if (_role == 'dosen' &&
        ((pendingCode.isNotEmpty && pendingTitle.isEmpty) ||
            (pendingCode.isEmpty && pendingTitle.isNotEmpty))) {
      final msg = isEn
          ? 'Please complete both Course Code and Course Name.'
          : 'Lengkapi Kode MK dan Nama Mata Kuliah sebelum menyimpan.';
      setState(() => _courseFeedbackError = msg);
      _showErrorSnackBar(msg);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMsg = null;
      _courseFeedbackError = null;
    });

    try {
      await widget.db.collection('users').doc(widget.docId).set({
        'name': name,
        'email': _email,
        'identityNumber': _idNumCtrl.text.trim(),
        'role': _role,
        'isActive': _isActive,
        'xp': _xp,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (_role == 'dosen' &&
          pendingCode.isNotEmpty &&
          pendingTitle.isNotEmpty) {
        final timeRange = _newTimeCtrl.text.trim();
        final room = _newRoomCtrl.text.trim();
        await widget.db.collection('courses').add({
          'code': pendingCode,
          'title': pendingTitle,
          'sks': int.tryParse(_newSksCtrl.text.trim()) ?? 3,
          'semester': _newSemester,
          'day': _newDay,
          'timeRange': timeRange.isNotEmpty ? timeRange : '08:00 - 10:30',
          'room': room.isNotEmpty ? room : 'Ruang Kuliah',
          'description': '',
          'lecturerEmail': _email,
          'lecturerName': name,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            widget.controller.t(
              'Perubahan data pengguna & jadwal disimpan.',
              'User details & schedule saved.',
            ),
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      final errMsg = 'Gagal menyimpan perubahan: $e';
      setState(() {
        _isSaving = false;
        _errorMsg = errMsg;
      });
      _showErrorSnackBar(errMsg);
    }
  }

  Future<void> _confirmDeleteUser() async {
    final isEn = widget.controller.isEnglish;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isEn ? 'Delete User Data?' : 'Hapus Data Pengguna?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          isEn
              ? 'This removes the user profile document from Firestore. Continue?'
              : 'Tindakan ini akan menghapus dokumen profil pengguna dari Firestore. Lanjutkan?',
          style: GoogleFonts.dmSans(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isEn ? 'Cancel' : 'Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: Text(isEn ? 'Delete' : 'Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await widget.db.collection('users').doc(widget.docId).delete();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);
    final fillBg = isDark
        ? AppColors.darkSurfaceElevated
        : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
        title: Text(
          isEn ? 'Edit User Profile' : 'Detail & Edit Pengguna',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        actions: [
          IconButton(
            tooltip: isEn ? 'Delete User' : 'Hapus Pengguna',
            onPressed: _confirmDeleteUser,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: Colors.red.shade400,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: fillBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.alternate_email_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn ? 'Account Email' : 'Email Akun',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11.5,
                                  color: subColor,
                                ),
                              ),
                              Text(
                                _email,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_errorMsg != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        _errorMsg!,
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    isEn ? 'Full Name' : 'Nama Lengkap',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameCtrl,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Role' : 'Hak Akses (Role)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _role,
                              dropdownColor: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : Colors.white,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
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
                              onChanged: (v) {
                                if (v != null) setState(() => _role = v);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NIM / NIDN / ID',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _idNumCtrl,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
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
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_role == 'dosen') ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: fillBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn
                                ? 'Assigned Courses & Schedules'
                                : 'Mata Kuliah & Jadwal yang Diampu',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          StreamBuilder<UserQuerySnapshot>(
                            stream: widget.db
                                .collection('courses')
                                .where('lecturerEmail', isEqualTo: _email)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFFECACA),
                                    ),
                                  ),
                                  child: Text(
                                    'Gagal membaca mata kuliah: ${snapshot.error}',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12,
                                      color: const Color(0xFFDC2626),
                                    ),
                                  ),
                                );
                              }

                              if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  !snapshot.hasData) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: LinearProgressIndicator(
                                    minHeight: 3,
                                    color: AppColors.primary,
                                  ),
                                );
                              }

                              final docs = snapshot.data?.docs ?? [];
                              if (docs.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    isEn
                                        ? 'No courses assigned yet. Fill in course & schedule below.'
                                        : 'Belum ada mata kuliah yang diampu. Isi mata kuliah & jadwal di bawah ini.',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12.5,
                                      color: subColor,
                                    ),
                                  ),
                                );
                              }

                              return Column(
                                children: docs.map((cDoc) {
                                  final cData = cDoc.data();
                                  final code = (cData['code'] ?? 'MK')
                                      .toString();
                                  final title =
                                      (cData['title'] ?? 'Mata Kuliah')
                                          .toString();
                                  final sks = (cData['sks'] ?? 3).toString();
                                  final day = (cData['day'] ?? 'Senin')
                                      .toString();
                                  final timeRange =
                                      (cData['timeRange'] ?? '08:00 - 10:30')
                                          .toString();
                                  final room = (cData['room'] ?? 'Ruang Kuliah')
                                      .toString();

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: surfaceColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: borderColor),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.14,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            code,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.primary,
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
                                                title,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: titleColor,
                                                    ),
                                              ),
                                              Text(
                                                '$sks SKS • $day, $timeRange · $room',
                                                style: GoogleFonts.dmSans(
                                                  fontSize: 11.5,
                                                  color: subColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: isEn
                                              ? 'Edit Course & Schedule'
                                              : 'Edit MK & Jadwal',
                                          onPressed: () => _openEditCoursePage(
                                            cDoc.id,
                                            cData,
                                          ),
                                          icon: Icon(
                                            Icons.edit_outlined,
                                            size: 18,
                                            color: subColor,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: isEn
                                              ? 'Remove Course'
                                              : 'Hapus MK',
                                          onPressed: () => widget.db
                                              .collection('courses')
                                              .doc(cDoc.id)
                                              .delete(),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                            color: Colors.red.shade400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                          if (_courseFeedbackError != null) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFFECACA),
                                ),
                              ),
                              child: Text(
                                _courseFeedbackError!,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: const Color(0xFFDC2626),
                                ),
                              ),
                            ),
                          ],
                          const Divider(height: 18),
                          Text(
                            isEn
                                ? 'Add Course & Schedule'
                                : 'Tambah Mata Kuliah & Jadwal Baru',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _newCodeCtrl,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: isEn ? 'Course Code' : 'Kode MK',
                                    hintText: 'PTI-201',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _newSksCtrl,
                                  keyboardType: TextInputType.number,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'SKS',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  initialValue: _newSemester,
                                  dropdownColor: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : Colors.white,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'Sem',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                  items: List.generate(
                                    8,
                                    (i) => DropdownMenuItem(
                                      value: i + 1,
                                      child: Text('${i + 1}'),
                                    ),
                                  ),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _newSemester = v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _newTitleCtrl,
                            style: GoogleFonts.dmSans(
                              fontSize: 13.5,
                              color: titleColor,
                            ),
                            decoration: InputDecoration(
                              labelText: isEn
                                  ? 'Course Name'
                                  : 'Nama Mata Kuliah',
                              hintText: 'Pemrograman Berorientasi Objek',
                              filled: true,
                              fillColor: surfaceColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: borderColor),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: DropdownButtonFormField<String>(
                                  initialValue: _newDay,
                                  dropdownColor: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : Colors.white,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: isEn ? 'Day' : 'Hari',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                  items: _kCourseDays
                                      .map(
                                        (d) => DropdownMenuItem(
                                          value: d,
                                          child: Text(d),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _newDay = v);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _newTimeCtrl,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13.5,
                                    color: titleColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: isEn ? 'Time' : 'Jam Kuliah',
                                    hintText: '08:00 - 10:30',
                                    filled: true,
                                    fillColor: surfaceColor,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: borderColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _newRoomCtrl,
                            style: GoogleFonts.dmSans(
                              fontSize: 13.5,
                              color: titleColor,
                            ),
                            decoration: InputDecoration(
                              labelText: isEn ? 'Room' : 'Ruangan',
                              hintText: 'Lab Komputer A2 • Gedung Tekno',
                              filled: true,
                              fillColor: surfaceColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: borderColor),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: _isAddingCourse
                                  ? null
                                  : _addInlineCourse,
                              icon: const Icon(Icons.add_rounded, size: 17),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(
                                  color: AppColors.primary,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              label: Text(
                                _isAddingCourse
                                    ? (isEn ? 'Adding...' : 'Menambahkan...')
                                    : (isEn
                                          ? 'Add Course & Schedule'
                                          : 'Tambahkan Mata Kuliah'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_role == 'mahasiswa') ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: fillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEn
                                      ? 'Learning Experience (XP)'
                                      : 'Perolehan XP Belajar',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                                Text(
                                  '$_xp XP',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12.5,
                                    color: subColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: _xp == 0
                                ? null
                                : () => setState(() => _xp = 0),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange.shade700,
                              side: BorderSide(color: Colors.orange.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              isEn ? 'Reset XP' : 'Reset ke 0',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppColors.primary,
                    title: Text(
                      isEn ? 'Account Active Status' : 'Status Akun Aktif',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    subtitle: Text(
                      _isActive
                          ? (isEn
                                ? 'User can sign in normally'
                                : 'Pengguna dapat masuk ke aplikasi secara normal')
                          : (isEn
                                ? 'Account is suspended from logging in'
                                : 'Akun ditangguhkan sementara'),
                      style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
                    ),
                    value: _isActive,
                    onChanged: (val) => setState(() => _isActive = val),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveChanges,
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
                        _isSaving
                            ? (isEn ? 'Saving...' : 'Menyimpan...')
                            : (isEn ? 'Save Changes' : 'Simpan Perubahan'),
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
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// HALAMAN 3: DAFTARKAN WHITELIST NIM (SATUAN & INPUT MASSAL / BULK)
// =============================================================================
class AdminAddNimPage extends StatefulWidget {
  final TechfiyController controller;

  const AdminAddNimPage({super.key, required this.controller});

  @override
  State<AdminAddNimPage> createState() => _AdminAddNimPageState();
}

class _AdminAddNimPageState extends State<AdminAddNimPage> {
  bool _isBulkMode = false;
  final _nimCtrl = TextEditingController();
  final _studentNameCtrl = TextEditingController();
  final _bulkCtrl = TextEditingController();
  bool _isSaving = false;
  String? _errorMsg;

  @override
  void dispose() {
    _nimCtrl.dispose();
    _studentNameCtrl.dispose();
    _bulkCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSingleNim() async {
    final isEn = widget.controller.isEnglish;
    final nim = _nimCtrl.text.trim();
    if (nim.isEmpty) {
      setState(() {
        _errorMsg = isEn
            ? 'Student NIM is required.'
            : 'Nomor NIM mahasiswa wajib diisi.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMsg = null;
    });

    final err = await widget.controller.addAllowedNim(
      nim: nim,
      studentName: _studentNameCtrl.text.trim(),
    );

    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isSaving = false;
        _errorMsg = err;
      });
    }
  }

  Future<void> _saveBulkNims() async {
    final isEn = widget.controller.isEnglish;
    final rawLines = _bulkCtrl.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (rawLines.isEmpty) {
      setState(() {
        _errorMsg = isEn
            ? 'Please enter at least one NIM line.'
            : 'Masukkan minimal satu baris NIM mahasiswa.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMsg = null;
    });

    int savedCount = 0;
    for (final line in rawLines) {
      String nim = line;
      String name = '';
      final sepIdx = line.indexOf(RegExp(r'[-,;\t]'));
      if (sepIdx != -1) {
        nim = line.substring(0, sepIdx).trim();
        name = line.substring(sepIdx + 1).trim();
      }
      if (nim.isEmpty) continue;
      final err = await widget.controller.addAllowedNim(
        nim: nim,
        studentName: name,
      );
      if (err == null) savedCount++;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        content: Text(
          widget.controller.t(
            '$savedCount NIM berhasil ditambahkan ke whitelist.',
            '$savedCount NIMs added to whitelist.',
          ),
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);
    final fillBg = isDark
        ? AppColors.darkSurfaceElevated
        : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
        title: Text(
          isEn ? 'Register Allowed NIM' : 'Daftarkan NIM Mahasiswa',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: fillBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _NimModeButton(
                            label: isEn ? 'Single NIM' : 'Satu NIM',
                            active: !_isBulkMode,
                            onTap: () => setState(() {
                              _isBulkMode = false;
                              _errorMsg = null;
                            }),
                          ),
                        ),
                        Expanded(
                          child: _NimModeButton(
                            label: isEn
                                ? 'Bulk Import (Multi-line)'
                                : 'Input Massal (Banyak NIM)',
                            active: _isBulkMode,
                            onTap: () => setState(() {
                              _isBulkMode = true;
                              _errorMsg = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_errorMsg != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        _errorMsg!,
                        style: GoogleFonts.dmSans(
                          fontSize: 12.5,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  if (!_isBulkMode) ...[
                    Text(
                      isEn ? 'Student NIM' : 'Nomor NIM',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nimCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: titleColor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Contoh: 23051204018',
                        hintStyle: GoogleFonts.dmSans(
                          fontSize: 13.5,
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
                    const SizedBox(height: 16),
                    Text(
                      isEn ? 'Student Name' : 'Nama Mahasiswa',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _studentNameCtrl,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: titleColor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Alimiana',
                        hintStyle: GoogleFonts.dmSans(
                          fontSize: 13.5,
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
                  ] else ...[
                    Text(
                      isEn
                          ? 'Paste NIM List (One per line)'
                          : 'Tempel Daftar NIM (Satu mahasiswa per baris)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _bulkCtrl,
                      minLines: 6,
                      maxLines: 12,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 13,
                        color: titleColor,
                      ),
                      decoration: InputDecoration(
                        hintText: '23051204018 - Alimiana\n23051204019 - Budi Santoso\n23051204020',
                        hintStyle: GoogleFonts.jetBrainsMono(
                          fontSize: 12.5,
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
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : (_isBulkMode ? _saveBulkNims : _saveSingleNim),
                      icon: const Icon(Icons.verified_rounded, size: 18),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      label: Text(
                        _isSaving
                            ? (isEn ? 'Saving...' : 'Menyimpan...')
                            : (_isBulkMode
                                  ? (isEn
                                        ? 'Save All NIMs'
                                        : 'Simpan Semua NIM')
                                  : (isEn
                                        ? 'Save NIM'
                                        : 'Simpan ke Whitelist NIM')),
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
          ),
        ),
      ),
    );
  }
}

class _NimModeButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NimModeButton({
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
