import 'package:flutter/material.dart';

import '../../state/techfiy_controller.dart';

class ManualBookScreen extends StatelessWidget {
  final TechfiyController controller;
  final VoidCallback onBack;

  const ManualBookScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });

  static const Color _emeraldPrimary = Color(0xFF0E7A5F);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A1F24) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE5E7EB);

    final guides = [
      (
        '1. Memulai & Navigasi Portal',
        '1. Getting Started & Portal Navigation',
        'Gunakan lima tab utama (Dashboard, Kelas, Materi, Diskusi, Profil) di bagian bawah pada ponsel atau sidebar kiri di layar desktop untuk berpindah antar modul dengan cepat.',
        'Use the five main tabs (Dashboard, Class, Lessons, Discussion, Profile) at the bottom on mobile or left sidebar on desktop to switch modules quickly.',
      ),
      (
        '2. Sistem Level & XP Belajar',
        '2. Learning Level & XP System',
        'Membuka modul bab memberi +25 XP, mengunduh materi +15 XP, menonton video belajar di YouTube +30 XP, mengirim Tugas +35 XP, Pretest +40 XP, Posttest +60 XP, dan berdiskusi +15 XP/topik atau +10 XP/balasan. Tersedia pula Check-in XP Harian selama 7 hari.',
        'Opening chapter modules grants +25 XP, downloading material +15 XP, watching YouTube videos +30 XP, submitting assignments +35 XP, Pretest +40 XP, Posttest +60 XP, and discussion +15 XP/topic or +10 XP/reply. Daily XP Check-in is also available for 7 days.',
      ),
      (
        '3. Alur Belajar Ideal per Mata Kuliah',
        '3. Ideal Study Flow per Course',
        'Mulai dengan Pretest untuk mengukur pemahaman awal, pelajari serta unduh Bab 1–5 dan kerjakan Tugas di menu Materi, tonton Video Belajar di YouTube, berdiskusi jika ada kendala, lalu tutup dengan Posttest.',
        'Start with Pretest to measure initial readiness, study and download Chapters 1–5 and complete Tasks in Lessons, watch Learning Videos on YouTube, discuss questions, and finish with Posttest.',
      ),
      (
        '4. Presensi QR & Pengumpulan Tugas',
        '4. QR Attendance & Assignment Submission',
        'Buka tab Kelas untuk memindai QR Presensi dosen dengan kamera mahasiswa, memantau rekap kehadiran per mata kuliah, atau langsung mengakses halaman Tugas pada mata kuliah terkait.',
        'Open the Class tab to scan lecturer QR attendance, monitor attendance summaries per course, or access Assignments on the corresponding course.',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      children: [
        Row(
          children: [
            IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
            const SizedBox(width: 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.t(
                    'Manual Book — Techfiy',
                    'Manual Book — Techfiy',
                  ),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  controller.t('Panduan Penggunaan', 'Usage Guide'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...guides.map(
          (g) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.menu_book_outlined,
                      size: 16,
                      color: _emeraldPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.t(g.$1, g.$2),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  controller.t(g.$3, g.$4),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
