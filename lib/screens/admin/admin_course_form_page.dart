import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

typedef CourseJsonMap = Map<String, dynamic>;
typedef DosenEntryMap = Map<String, String>;

class AdminCourseFormPage extends StatefulWidget {
  final TechfiyController controller;
  final FirebaseFirestore db;
  final String? docId;
  final CourseJsonMap? existingData;
  final List<CourseJsonMap> dosenList;

  const AdminCourseFormPage({
    super.key,
    required this.controller,
    required this.db,
    this.docId,
    this.existingData,
    this.dosenList = const [],
  });

  @override
  State<AdminCourseFormPage> createState() => _AdminCourseFormPageState();
}

class _AdminCourseFormPageState extends State<AdminCourseFormPage> {
  static const List<String> _dayOptions = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  late final TextEditingController _codeCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _sksCtrl;
  late final TextEditingController _timeRangeCtrl;
  late final TextEditingController _roomCtrl;
  late final TextEditingController _descCtrl;

  late int _semester;
  late String _selectedDay;
  String? _selectedLecturerEmail;
  bool _isSaving = false;
  String? _errorMsg;

  bool get _isEdit => widget.docId != null;

  List<DosenEntryMap> get _normalizedDosenList {
    final map = <String, String>{};
    for (final item in widget.dosenList) {
      final email = (item['email'] ?? '').toString().trim().toLowerCase();
      final name = (item['name'] ?? email).toString().trim();
      if (email.isNotEmpty) {
        map[email] = name.isNotEmpty ? name : email;
      }
    }
    final existingEmail = (widget.existingData?['lecturerEmail'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
    final existingName = (widget.existingData?['lecturerName'] ?? '')
        .toString()
        .trim();
    if (existingEmail.isNotEmpty && !map.containsKey(existingEmail)) {
      map[existingEmail] = existingName.isNotEmpty
          ? existingName
          : existingEmail;
    }
    return map.entries
        .map((e) => {'email': e.key, 'name': e.value})
        .toList();
  }

  @override
  void initState() {
    super.initState();
    final data = widget.existingData ?? <String, dynamic>{};
    _codeCtrl = TextEditingController(text: (data['code'] ?? '').toString());
    _titleCtrl = TextEditingController(text: (data['title'] ?? '').toString());
    _sksCtrl = TextEditingController(text: (data['sks'] ?? 3).toString());
    _timeRangeCtrl = TextEditingController(
      text: (data['timeRange'] ?? '').toString(),
    );
    _roomCtrl = TextEditingController(text: (data['room'] ?? '').toString());
    _descCtrl = TextEditingController(
      text: (data['description'] ?? '').toString(),
    );

    final rawSem = (data['semester'] as num?)?.toInt() ?? 2;
    _semester = (rawSem >= 1 && rawSem <= 8) ? rawSem : 2;

    final rawDay = (data['day'] ?? 'Senin').toString().trim();
    _selectedDay = _dayOptions.contains(rawDay) ? rawDay : 'Senin';

    final list = _normalizedDosenList;
    final initialEmail = (data['lecturerEmail'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
    if (initialEmail.isNotEmpty &&
        list.any((d) => d['email'] == initialEmail)) {
      _selectedLecturerEmail = initialEmail;
    } else if (list.isNotEmpty) {
      _selectedLecturerEmail = list.first['email'];
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _sksCtrl.dispose();
    _timeRangeCtrl.dispose();
    _roomCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    final isEn = widget.controller.isEnglish;
    final code = _codeCtrl.text.trim().toUpperCase();
    final title = _titleCtrl.text.trim();
    final sks = int.tryParse(_sksCtrl.text.trim()) ?? 3;
    final timeRange = _timeRangeCtrl.text.trim();
    final room = _roomCtrl.text.trim();
    final desc = _descCtrl.text.trim();

    if (code.isEmpty || title.isEmpty) {
      setState(() {
        _errorMsg = isEn
            ? 'Course code and name are required.'
            : 'Kode MK dan Nama Mata Kuliah wajib diisi.';
      });
      return;
    }

    if (timeRange.isEmpty || room.isEmpty) {
      setState(() {
        _errorMsg = isEn
            ? 'Class time and room are required for schedule sync.'
            : 'Jam Kuliah dan Ruangan wajib diisi agar jadwal kelas tersinkron.';
      });
      return;
    }

    final dosenEntry = _normalizedDosenList.firstWhere(
      (d) => d['email'] == _selectedLecturerEmail,
      orElse: () => {'email': '', 'name': ''},
    );

    setState(() {
      _isSaving = true;
      _errorMsg = null;
    });

    final payload = <String, dynamic>{
      'code': code,
      'title': title,
      'sks': sks,
      'semester': _semester,
      'day': _selectedDay,
      'timeRange': timeRange,
      'room': room,
      'description': desc,
      'lecturerEmail': dosenEntry['email'] ?? '',
      'lecturerName': dosenEntry['name'] ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (_isEdit) {
        await widget.db
            .collection('courses')
            .doc(widget.docId)
            .update(payload);
      } else {
        payload['createdAt'] = FieldValue.serverTimestamp();
        await widget.db.collection('courses').add(payload);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            widget.controller.t(
              'Mata kuliah & jadwal berhasil disimpan.',
              'Course & schedule saved successfully.',
            ),
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMsg = 'Gagal menyimpan mata kuliah: $e';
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

    final dosenItems = _normalizedDosenList;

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
          _isEdit
              ? (isEn ? 'Edit Course & Schedule' : 'Edit Mata Kuliah & Jadwal')
              : (isEn ? 'Add New Course' : 'Tambah Mata Kuliah Baru'),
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
                  if (_errorMsg != null) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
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
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Course Code' : 'Kode MK',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _codeCtrl,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: titleColor,
                              ),
                              decoration: InputDecoration(
                                hintText: 'PTI-201',
                                hintStyle: GoogleFonts.dmSans(color: subColor),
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
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _sksCtrl,
                              keyboardType: TextInputType.number,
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Semester',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<int>(
                              initialValue: _semester,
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
                              items: List.generate(
                                8,
                                (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: Text('${i + 1}'),
                                ),
                              ),
                              onChanged: (v) {
                                if (v != null) setState(() => _semester = v);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEn ? 'Course Name' : 'Nama Mata Kuliah',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleCtrl,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Pemrograman Berorientasi Objek',
                      hintStyle: GoogleFonts.dmSans(color: subColor),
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
                    isEn ? 'Lecturer' : 'Dosen Pengampu',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedLecturerEmail,
                    isExpanded: true,
                    dropdownColor: isDark
                        ? AppColors.darkSurfaceElevated
                        : Colors.white,
                    style: GoogleFonts.dmSans(fontSize: 14, color: titleColor),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: fillBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                    items: dosenItems.map((d) {
                      return DropdownMenuItem<String>(
                        value: d['email'],
                        child: Text(
                          '${d['name']} (${d['email']})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedLecturerEmail = v),
                  ),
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
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 17,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isEn
                                  ? 'Class Schedule & Room'
                                  : 'Jadwal Kuliah & Ruangan',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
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
                                    isEn ? 'Day' : 'Hari',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String>(
                                    initialValue: _selectedDay,
                                    dropdownColor: isDark
                                        ? AppColors.darkSurfaceElevated
                                        : Colors.white,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 13.5,
                                      color: titleColor,
                                    ),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: surfaceColor,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: borderColor,
                                        ),
                                      ),
                                    ),
                                    items: _dayOptions
                                        .map(
                                          (d) => DropdownMenuItem(
                                            value: d,
                                            child: Text(d),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _selectedDay = v);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isEn ? 'Time Slot' : 'Jam Kuliah',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: _timeRangeCtrl,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 13.5,
                                      color: titleColor,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '08:00 - 10:30',
                                      hintStyle: GoogleFonts.dmSans(
                                        color: subColor,
                                      ),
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
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isEn ? 'Classroom / Lab' : 'Ruangan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _roomCtrl,
                          style: GoogleFonts.dmSans(
                            fontSize: 13.5,
                            color: titleColor,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Lab Komputer A2 • Gedung Tekno',
                            hintStyle: GoogleFonts.dmSans(color: subColor),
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
                  const SizedBox(height: 16),
                  Text(
                    isEn
                        ? 'Course Description (Optional)'
                        : 'Deskripsi Singkat Mata Kuliah (Opsional)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _descCtrl,
                    minLines: 3,
                    maxLines: 5,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
                    decoration: InputDecoration(
                      hintText:
                          'Ringkasan capaian pembelajaran atau topik utama mata kuliah...',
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
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveCourse,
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
                            : (isEn
                                  ? 'Save Course & Schedule'
                                  : 'Simpan Mata Kuliah'),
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