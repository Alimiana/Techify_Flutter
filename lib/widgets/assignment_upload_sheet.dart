import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../state/techfiy_controller.dart';
import '../theme/app_theme.dart';

// =============================================================================
// KONFIGURASI CLOUDINARY (100% GRATIS TANPA KARTU KREDIT)
// Ganti nilai di bawah ini dengan Cloud Name & Upload Preset dari Dashboard Anda
// =============================================================================
const String _cloudinaryCloudName = 'tbpmpmwi';
const String _cloudinaryUploadPreset = 'techify_tugas';

/// Panggil fungsi ini dari tombol "Kumpulkan Tugas" / "Upload Tugas"
Future<void> showAssignmentUploadSheet({
  required BuildContext context,
  required TechfiyController controller,
  required String assignmentId,
  required String assignmentTitle,
  required String courseName,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _AssignmentUploadSheetBody(
      controller: controller,
      assignmentId: assignmentId,
      assignmentTitle: assignmentTitle,
      courseName: courseName,
    ),
  );
}

class _AssignmentUploadSheetBody extends StatefulWidget {
  final TechfiyController controller;
  final String assignmentId;
  final String assignmentTitle;
  final String courseName;

  const _AssignmentUploadSheetBody({
    required this.controller,
    required this.assignmentId,
    required this.assignmentTitle,
    required this.courseName,
  });

  @override
  State<_AssignmentUploadSheetBody> createState() =>
      _AssignmentUploadSheetBodyState();
}

class _AssignmentUploadSheetBodyState
    extends State<_AssignmentUploadSheetBody> {
  final TextEditingController _noteController = TextEditingController();
  PlatformFile? _selectedFile;
  bool _isUploading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Future<void> _pickFileFromDeviceOrDrive() async {
    setState(() => _errorMessage = null);
    final isEn = widget.controller.isEnglish;

    try {
      // Membuka File Manager bawaan HP (terhubung langsung ke Google Drive & penyimpanan lokal)
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        withData: true,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'zip',
          'rar',
          'java',
          'py',
          'sql',
          'txt',
          'png',
          'jpg',
          'jpeg',
        ],
      );

      if (result == null || result.isEmpty) return;

      final picked = result.first;
      // Batas file paket gratis Cloudinary adalah 10 MB untuk raw/PDF & 10 MB gambar
      if (picked.size > 10 * 1024 * 1024) {
        setState(() {
          _errorMessage = isEn
              ? 'Maximum file size is 10 MB.'
              : 'Ukuran file maksimal adalah 10 MB.';
        });
        return;
      }

      if (picked.bytes == null) {
        setState(() {
          _errorMessage = isEn
              ? 'Unable to read file bytes. Make sure the file is available offline.'
              : 'Gagal membaca isi file. Pastikan file dapat diakses dari penyimpanan.';
        });
        return;
      }

      setState(() {
        _selectedFile = picked;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = isEn
            ? 'Failed to open file manager: $e'
            : 'Gagal membuka File Manager: $e';
      });
    }
  }

  Future<void> _submitAssignment() async {
    final file = _selectedFile;
    if (file == null || file.bytes == null || _isUploading) return;

    final isEn = widget.controller.isEnglish;

    if (_cloudinaryCloudName == 'ISI_CLOUD_NAME_ANDA_DI_SINI' ||
        _cloudinaryCloudName.trim().isEmpty) {
      setState(() {
        _errorMessage = isEn
            ? 'Please set _cloudinaryCloudName in assignment_upload_sheet.dart first.'
            : 'Isi terlebih dahulu _cloudinaryCloudName di file assignment_upload_sheet.dart.';
      });
      return;
    }

    final userName = widget.controller.currentUser?.name ?? 'Alimiana';
    final userId = widget.controller.currentUser?.email ?? userName;

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      // Endpoint /auto/upload otomatis mendeteksi PDF, DOCX, ZIP, kode sumber, maupun gambar
      final uploadUri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/auto/upload',
      );

      final request = http.MultipartRequest('POST', uploadUri)
        ..fields['upload_preset'] = _cloudinaryUploadPreset
        ..fields['folder'] = 'techify_assignments/${widget.assignmentId}'
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            file.bytes!,
            filename: file.name,
          ),
        );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errBody = jsonDecode(response.body);
        final detail =
            errBody['error']?['message'] ?? 'HTTP ${response.statusCode}';
        throw Exception(detail);
      }

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      final downloadUrl = (responseData['secure_url'] ?? '').toString();

      // Simpan metadata & link unduhan file ke Cloud Firestore
      await FirebaseFirestore.instance.collection('assignment_submissions').add(
        {
          'assignmentId': widget.assignmentId,
          'assignmentTitle': widget.assignmentTitle,
          'courseName': widget.courseName,
          'studentId': userId,
          'studentName': userName,
          'fileName': file.name,
          'fileExtension': (file.extension ?? 'file').toUpperCase(),
          'fileSizeBytes': (0 ?? 0),
          'fileUrl': downloadUrl,
          'note': _noteController.text.trim(),
          'status': 'Terkumpul',
          'grade': null,
          'submittedAt': FieldValue.serverTimestamp(),
        },
      );

      widget.controller.addXp(
        30,
        titleId: 'Tugas - ${widget.assignmentTitle}',
        titleEn: 'Assignment - ${widget.assignmentTitle}',
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            isEn
                ? 'Assignment "${file.name}" submitted successfully! (+30 XP)'
                : 'Tugas "${file.name}" berhasil dikumpulkan! (+30 XP)',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _errorMessage = isEn
              ? 'Upload failed: $e'
              : 'Gagal mengunggah tugas: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final cardBg = isDark
        ? AppColors.darkSurfaceElevated
        : const Color(0xFFF8FAFC);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? 'Submit Assignment' : 'Kumpulkan Tugas',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.courseName} Â· ${widget.assignmentTitle}',
                        maxLines: 1,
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
                  onPressed: _isUploading ? null : () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: subColor),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Area Pilih File (File Manager / Google Drive HP)
            InkWell(
              onTap: _isUploading ? null : _pickFileFromDeviceOrDrive,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 22,
                ),
                decoration: BoxDecoration(
                  color: _selectedFile != null
                      ? (isDark
                            ? AppColors.primary.withValues(alpha: 0.14)
                            : const Color(0xFFF0FDFA))
                      : cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedFile != null
                        ? AppColors.primary
                        : borderColor,
                    width: _selectedFile != null ? 1.5 : 1,
                  ),
                ),
                child: _selectedFile == null
                    ? Column(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.upload_file_rounded,
                              size: 24,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isEn
                                ? 'Choose File from File Manager or Google Drive'
                                : 'Pilih File dari File Manager atau Google Drive',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'PDF, DOCX, ZIP, JAVA, PY, SQL, PNG/JPG (Maks. 10 MB)',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmSans(
                              fontSize: 11.5,
                              color: subColor,
                            ),
                          ),
                        ],
                      )
                    : Row(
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
                                (_selectedFile!.extension ?? 'FILE')
                                    .toUpperCase(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedFile!.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatBytes(_selectedFile!.size),
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: subColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _isUploading
                                ? null
                                : _pickFileFromDeviceOrDrive,
                            child: Text(
                              isEn ? 'Change' : 'Ganti',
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
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: GoogleFonts.dmSans(
                  fontSize: 12.5,
                  color: Colors.red.shade400,
                ),
              ),
            ],

            const SizedBox(height: 14),

            Text(
              isEn
                  ? 'Note for Lecturer (Optional)'
                  : 'Catatan untuk Dosen (Opsional)',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _noteController,
              enabled: !_isUploading,
              minLines: 2,
              maxLines: 3,
              style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
              decoration: InputDecoration(
                hintText: isEn
                    ? 'e.g., Link to GitHub repository or additional explanation...'
                    : 'Contoh: Keterangan pengerjaan atau link repository...',
                hintStyle: GoogleFonts.dmSans(fontSize: 13, color: subColor),
                filled: true,
                fillColor: cardBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
              ),
            ),

            if (_isUploading) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  backgroundColor: borderColor,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isEn
                    ? 'Uploading file to Cloud...'
                    : 'Sedang mengunggah file tugas ke Cloud...',
                style: GoogleFonts.dmSans(fontSize: 12, color: subColor),
              ),
            ],

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: (_selectedFile == null || _isUploading)
                    ? null
                    : _submitAssignment,
                icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                label: Text(
                  _isUploading
                      ? (isEn ? 'Submitting...' : 'Mengirim Tugas...')
                      : (isEn
                            ? 'Submit Assignment (+30 XP)'
                            : 'Kumpulkan Tugas (+30 XP)'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Riwayat File Tugas yang Sudah Dikumpulkan (Real-Time Firestore)
            Text(
              isEn ? 'Submission History' : 'Riwayat Pengumpulan Tugas Ini',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder <
                QuerySnapshot >>
                    (
                      stream: FirebaseFirestore.instance
                          .collection('assignment_submissions')
                          .where('assignmentId', isEqualTo: widget.assignmentId)
                          .snapshots(),
                      builder: (context, snap) {
                        final docs = snap.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return Text(
                            isEn
                                ? 'No files submitted yet.'
                                : 'Belum ada file tugas yang dikumpulkan.',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: subColor,
                            ),
                          );
                        }
                        return Column(
                          children: docs.map((doc) {
                            final d = doc.data();
                            final fileName = (d['fileName'] ?? 'Tugas')
                                .toString();
                            final studentName = (d['studentName'] ?? '')
                                .toString();
                            final fileUrl = (d['fileUrl'] ?? '').toString();
                            final grade = d['grade'];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.description_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fileName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: titleColor,
                                          ),
                                        ),
                                        Text(
                                          grade != null
                                              ? '$studentName Â· Nilai: $grade'
                                              : '$studentName Â· Terkumpul',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 11.5,
                                            color: subColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (fileUrl.isNotEmpty)
                                    IconButton(
                                      tooltip: isEn ? 'Open File' : 'Buka File',
                                      onPressed: () async {
                                        final uri = Uri.tryParse(fileUrl);
                                        if (uri != null) {
                                          await launchUrl(
                                            uri,
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.open_in_new_rounded,
                                        size: 17,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
          ],
        ),
      ),
    );
  }
}



