import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/materi_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import 'lecturer_widgets.dart';

class LecturerMateriScreen extends StatelessWidget {
  final TechfiyController controller;

  const LecturerMateriScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return LPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(controller.t('Kelola Materi', 'Manage Materials'),
              style: lHeading(context, size: 22)),
          const SizedBox(height: 2),
          Text(
            controller.t('Atur materi, tugas, dan soal tes.',
                'Manage materials, assignments, and test questions.'),
            style: lBody(context, size: 14),
          ),
          const SizedBox(height: 16),
          LecturerRuangMateri(controller: controller),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  RUANG MATERI
//  Dipindahkan dari halaman materi mahasiswa: BAB → materi → pretest/posttest,
//  lengkap dengan skor dan pembahasan. Data ada di lib/data/materi_data.dart.
// ════════════════════════════════════════════════════════════════════════════

class LecturerRuangMateri extends StatefulWidget {
  final TechfiyController controller;

  const LecturerRuangMateri({super.key, required this.controller});

  @override
  State<LecturerRuangMateri> createState() => _LecturerRuangMateriState();
}

class _LecturerRuangMateriState extends State<LecturerRuangMateri> {
  TechfiyController get c => widget.controller;

  List<MateriBab> get _babs => MateriStore.babs;

  Future<String?> _askText({
    required String title,
    required String label,
    String initial = '',
  }) async {
    final ctrl = TextEditingController(text: initial);
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          final p = LPalette.of(dialogContext);
          return AlertDialog(
            backgroundColor: p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(title, style: lHeading(dialogContext)),
            content: TextField(
              controller: ctrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: label,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(c.t('Batal', 'Cancel')),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: () {
                  final text = ctrl.text.trim();
                  if (text.isEmpty) return;
                  Navigator.of(dialogContext).pop(text);
                },
                child: Text(c.t('Simpan', 'Save')),
              ),
            ],
          );
        },
      );
    } finally {
      ctrl.dispose();
    }
  }

  Future<bool> _confirm(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final p = LPalette.of(dialogContext);
        return AlertDialog(
          backgroundColor: p.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(title, style: lHeading(dialogContext)),
          content: Text(message, style: lBody(dialogContext, size: 13.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(c.t('Batal', 'Cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.roseFg),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(c.t('Hapus', 'Delete')),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _addBab() async {
    final title = await _askText(
      title: c.t('Tambah BAB', 'Add Chapter'),
      label: c.t('Nama BAB', 'Chapter name'),
    );
    if (!mounted || title == null) return;
    setState(() {
      _babs.add(MateriBab(
        judul: title,
        deskripsi: c.t('BAB baru', 'New chapter'),
        materi: [],
      ));
    });
    showLSnack(context, c.t('BAB berhasil ditambahkan.', 'Chapter added.'));
  }

  Future<void> _addMateri(MateriBab bab) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final durCtrl = TextEditingController(text: '20 menit');
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final p = LPalette.of(dialogContext);
          InputDecoration deco(String label) => InputDecoration(
            labelText: label,
            alignLabelWithHint: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          );
          return AlertDialog(
            backgroundColor: p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              c.t('Tambah Materi', 'Add Material'),
              style: lHeading(dialogContext),
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      autofocus: true,
                      decoration: deco(c.t('Judul materi', 'Material title')),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      decoration: deco(c.t('Deskripsi singkat', 'Short description')),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: bodyCtrl,
                      minLines: 4,
                      maxLines: 8,
                      decoration: deco(c.t('Isi materi', 'Material content')),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: durCtrl,
                      decoration: deco(c.t('Durasi baca', 'Reading time')),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(c.t('Batal', 'Cancel')),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty ||
                      bodyCtrl.text.trim().isEmpty) {
                    return;
                  }
                  Navigator.of(dialogContext).pop(true);
                },
                child: Text(c.t('Simpan', 'Save')),
              ),
            ],
          );
        },
      );
      if (ok != true || !mounted) return;
      setState(() {
        bab.materi.add(MateriItem(
          judul: titleCtrl.text.trim(),
          deskripsi: descCtrl.text.trim().isEmpty
              ? c.t('Materi baru', 'New material')
              : descCtrl.text.trim(),
          isi: bodyCtrl.text.trim(),
          durasi: durCtrl.text.trim().isEmpty ? '-' : durCtrl.text.trim(),
          kategori: c.t('Tambahan', 'Additional'),
          pretest: <MateriQuestion>[],
          posttest: <MateriQuestion>[],
        ));
      });
      showLSnack(
        context,
        c.t(
          'Materi ditambahkan. Buka materi untuk membuat soal pretest & posttest.',
          'Material added. Open it to create pretest & posttest questions.',
        ),
      );
    } finally {
      titleCtrl.dispose();
      descCtrl.dispose();
      bodyCtrl.dispose();
      durCtrl.dispose();
    }
  }

  Future<void> _deleteBab(int index) async {
    final bab = _babs[index];
    final yes = await _confirm(
      c.t('Hapus BAB?', 'Delete chapter?'),
      c.t(
        '"${bab.judul}" beserta ${bab.materi.length} materi di dalamnya akan dihapus.',
        '"${bab.judul}" and its ${bab.materi.length} materials will be deleted.',
      ),
    );
    if (!yes || !mounted) return;
    setState(() => _babs.remove(bab));
  }

  Future<void> _deleteMateri(MateriBab bab, MateriItem item) async {
    final yes = await _confirm(
      c.t('Hapus materi?', 'Delete material?'),
      c.t(
        '"${item.judul}" beserta soal pretest & posttest-nya akan dihapus.',
        '"${item.judul}" and its pretest & posttest will be deleted.',
      ),
    );
    if (!yes || !mounted) return;
    setState(() => bab.materi.remove(item));
  }

  Future<void> _open(MateriItem item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MateriDetailPage(
          item: item,
          controller: c,
          asLecturer: true,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _stat(BuildContext context, String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: lHeading(context, size: 20, color: color)),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: lBody(context, size: 11.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.t('Ruang Materi Techify', 'Techify Materials Room'),
                style: lHeading(context, size: 16),
              ),
              const SizedBox(height: 4),
              Text(
                c.t(
                  'Kelola BAB dan materi, buat soal pretest & posttest, lalu '
                      'coba kerjakan untuk melihat skor dan pembahasan.',
                  'Manage chapters and materials, create pretest & posttest '
                      'questions, then try them to see the score and explanations.',
                ),
                style: lBody(context, size: 12.5),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat(context, '${_babs.length}', 'BAB', AppColors.tealFg),
                  _stat(context, '${MateriStore.totalMateri}',
                      c.t('Materi', 'Materials'), AppColors.skyFg),
                  _stat(context, '${MateriStore.totalSoal}',
                      c.t('Soal', 'Questions'), AppColors.violetFg),
                  _stat(
                    context,
                    '${MateriStore.totalPoin(asLecturer: true)}',
                    c.t('Poin uji', 'Trial pts'),
                    AppColors.amberFg,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                c.t('Daftar BAB dan Materi', 'Chapters & Materials'),
                style: lHeading(context, size: 15),
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _addBab,
              icon: const Icon(Icons.create_new_folder_outlined, size: 18),
              label: Text(c.t('Tambah BAB', 'Add Chapter')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_babs.isEmpty)
          LCard(
            child: Center(
              child: Text(
                c.t('Belum ada BAB. Tekan Tambah BAB.',
                    'No chapters yet. Tap Add Chapter.'),
                style: lBody(context),
              ),
            ),
          ),
        ...List.generate(_babs.length, (babIndex) {
          final bab = _babs[babIndex];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LCard(
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  key: ValueKey('bab-${identityHashCode(bab)}'),
                  initiallyExpanded: babIndex == 0,
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  leading: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(bab.judul, style: lHeading(context, size: 14)),
                  subtitle: Text(
                    '${bab.materi.length} ${c.t('materi', 'materials')} • ${bab.deskripsi}',
                    style: lBody(context, size: 12),
                  ),
                  children: [
                    if (bab.materi.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            c.t('Belum ada materi di BAB ini.',
                                'No materials in this chapter yet.'),
                            style: lBody(context),
                          ),
                        ),
                      ),
                    ...bab.materi.map((item) {
                      final s = item.dosenScore;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: p.surfaceMuted,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: p.border),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _open(item),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Icon(Icons.description_outlined,
                                        size: 20, color: p.accent),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(item.judul,
                                            style: lHeading(context, size: 13.5)),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.deskripsi,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: lBody(context, size: 12),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            if (TugasMateri.semua.containsKey(item))
                                              LPill(
                                                text: c.t('Materi sudah di-upload',
                                                    'Material uploaded'),
                                                color: AppColors.emeraldFg,
                                              ),
                                            LPill(
                                              text: '${item.kategori} • ${item.durasi}',
                                              color: AppColors.skyFg,
                                            ),
                                            LPill(
                                              text: 'Pretest ${item.pretest.length} ${c.t('soal', 'Q')}'
                                                  '${s.nilaiPretest == null ? '' : ' • ${s.nilaiPretest}'}',
                                              color: AppColors.tealFg,
                                            ),
                                            LPill(
                                              text: 'Posttest ${item.posttest.length} ${c.t('soal', 'Q')}'
                                                  '${s.nilaiPosttest == null ? '' : ' • ${s.nilaiPosttest}'}',
                                              color: AppColors.emeraldFg,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    tooltip: c.t('Menu', 'Menu'),
                                    onSelected: (v) {
                                      if (v == 'hapus') _deleteMateri(bab, item);
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: 'hapus',
                                        child: Text(c.t('Hapus materi', 'Delete material')),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _addMateri(bab),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(c.t('Tambah Materi', 'Add Material')),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: c.t('Hapus BAB', 'Delete chapter'),
                          onPressed: () => _deleteBab(babIndex),
                          icon: const Icon(Icons.delete_outline_rounded),
                          color: AppColors.roseFg,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  DETAIL MATERI (dipakai dosen & mahasiswa)
// ════════════════════════════════════════════════════════════════════════════

class MateriDetailPage extends StatefulWidget {
  final MateriItem item;
  final TechfiyController? controller;

  /// true = tampilan dosen (ada bank soal & kunci, nilai = pratinjau dosen).
  /// false = tampilan mahasiswa (hanya membaca dan mengerjakan tes).
  final bool asLecturer;

  const MateriDetailPage({
    super.key,
    required this.item,
    required this.asLecturer,
    this.controller,
  });

  @override
  State<MateriDetailPage> createState() => _MateriDetailPageState();
}

class _MateriDetailPageState extends State<MateriDetailPage> {
  MateriItem get item => widget.item;
  MateriScore get score => item.scoreFor(asLecturer: widget.asLecturer);

  String t(String id, String en) => widget.controller?.t(id, en) ?? id;

  Future<void> _startQuiz({required bool isPretest}) async {
    final questions = isPretest ? item.pretest : item.posttest;
    final label = isPretest ? 'Pretest' : 'Posttest';

    if (questions.isEmpty) {
      showLSnack(
        context,
        widget.asLecturer
            ? t('Belum ada soal $label. Tambahkan dulu di Bank Soal.',
            'No $label questions yet. Add some in the Question Bank first.')
            : t('Soal $label untuk materi ini belum tersedia.',
            '$label questions for this material are not available yet.'),
      );
      return;
    }

    final alreadyScored =
    isPretest ? score.pretestSudahDapatPoin : score.posttestSudahDapatPoin;

    final result = await Navigator.of(context).push<MateriQuizResult>(
      MaterialPageRoute<MateriQuizResult>(
        builder: (_) => MateriQuizPage(
          title: '$label - ${item.judul}',
          questions: questions,
          controller: widget.controller,
        ),
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      if (isPretest) {
        score.nilaiPretest = result.score;
        if (!alreadyScored) {
          score.poinPretest = result.score;
          score.pretestSudahDapatPoin = true;
        }
      } else {
        score.nilaiPosttest = result.score;
        if (!alreadyScored) {
          score.poinPosttest = result.score;
          score.posttestSudahDapatPoin = true;
        }
      }
    });

    final gained = alreadyScored ? 0 : result.score;
    showLSnack(
      context,
      gained > 0
          ? t('Nilai $label: ${result.score}/100. +$gained poin!',
          '$label score: ${result.score}/100. +$gained points!')
          : t('Nilai $label: ${result.score}/100. Poin hanya dihitung pada percobaan pertama.',
          '$label score: ${result.score}/100. Points count on the first attempt only.'),
    );
  }

  Future<void> _addQuestion({required bool isPretest}) async {
    final q = await showDialog<MateriQuestion>(
      context: context,
      builder: (_) => _QuestionDialog(controller: widget.controller),
    );
    if (q == null || !mounted) return;
    setState(() => (isPretest ? item.pretest : item.posttest).add(q));
    showLSnack(context, t('Soal ditambahkan.', 'Question added.'));
  }

  void _deleteQuestion(List<MateriQuestion> list, int index) {
    setState(() => list.removeAt(index));
  }

  Widget _quizTile({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required int count,
    required int? lastScore,
    required VoidCallback onTap,
  }) {
    final p = LPalette.of(context);
    return LCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: lHeading(context, size: 14.5)),
                const SizedBox(height: 2),
                Text(desc, style: lBody(context, size: 12)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    LPill(
                      text: '$count ${t('soal', 'questions')}',
                      color: color,
                    ),
                    LPill(
                      text: lastScore == null
                          ? t('Belum dikerjakan', 'Not taken yet')
                          : '${t('Nilai terakhir', 'Last score')}: $lastScore/100',
                      color: lastScore == null ? p.sub : AppColors.emeraldFg,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: p.sub),
        ],
      ),
    );
  }

  Widget _questionBank({
    required String title,
    required List<MateriQuestion> list,
    required bool isPretest,
    required Color color,
  }) {
    final p = LPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('$title (${list.length})',
                  style: lHeading(context, size: 14)),
            ),
            TextButton.icon(
              onPressed: () => _addQuestion(isPretest: isPretest),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(t('Tambah Soal', 'Add Question')),
            ),
          ],
        ),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              t('Belum ada soal.', 'No questions yet.'),
              style: lBody(context),
            ),
          ),
        ...List.generate(list.length, (i) {
          final q = list[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${i + 1}. ${q.question}',
                          style: lHeading(context, size: 13.5),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: t('Hapus soal', 'Delete question'),
                        onPressed: () => _deleteQuestion(list, i),
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        color: AppColors.roseFg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...List.generate(q.options.length, (o) {
                    final correct = o == q.answer;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            correct
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: correct ? AppColors.emeraldFg : p.sub,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${String.fromCharCode(65 + o)}. ${q.options[o]}',
                              style: lBody(
                                context,
                                size: 12.5,
                                color: correct ? AppColors.emeraldFg : p.sub,
                                weight: correct ? FontWeight.w700 : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${t('Pembahasan', 'Explanation')}: ${q.explanation}',
                      style: lBody(context, size: 12.5, color: p.title),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);

    return Scaffold(
      backgroundColor: p.canvas,
      appBar: AppBar(
        backgroundColor: p.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('Detail Materi', 'Material Detail'),
            style: lHeading(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: p.border),
        ),
      ),
      body: LPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.judul, style: lHeading(context, size: 19)),
                  const SizedBox(height: 8),
                  LPill(
                    text: '${item.kategori} • ${item.durasi}',
                    color: AppColors.skyFg,
                  ),
                  const SizedBox(height: 12),
                  Text(item.deskripsi,
                      style: lHeading(context, size: 13.5, color: p.accent)),
                  const SizedBox(height: 10),
                  Text(
                    item.isi,
                    style: lBody(context, size: 14, color: p.title)
                        .copyWith(height: 1.65),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _TugasCard(
              item: item,
              controller: widget.controller,
              asLecturer: widget.asLecturer,
            ),
            const SizedBox(height: 20),
            Text(t('Evaluasi Pembelajaran', 'Learning Evaluation'),
                style: lHeading(context, size: 16)),
            const SizedBox(height: 4),
            Text(
              widget.asLecturer
                  ? t(
                'Coba kerjakan tes sebagai pratinjau. Skor = jumlah benar ÷ jumlah soal × 100. Pembahasan tampil setelah jawaban dikumpulkan.',
                'Take the tests as a preview. Score = correct ÷ total × 100. Explanations appear after submitting.',
              )
                  : t(
                'Skor = jumlah benar ÷ jumlah soal × 100. Pembahasan tampil setelah jawaban dikumpulkan.',
                'Score = correct ÷ total × 100. Explanations appear after submitting.',
              ),
              style: lBody(context, size: 12.5),
            ),
            const SizedBox(height: 12),
            _quizTile(
              title: 'Pretest',
              desc: t('Dikerjakan sebelum mempelajari materi.',
                  'Taken before studying the material.'),
              icon: Icons.assignment_outlined,
              color: AppColors.tealFg,
              count: item.pretest.length,
              lastScore: score.nilaiPretest,
              onTap: () => _startQuiz(isPretest: true),
            ),
            const SizedBox(height: 10),
            _quizTile(
              title: 'Posttest',
              desc: t('Dikerjakan setelah membaca materi.',
                  'Taken after reading the material.'),
              icon: Icons.fact_check_outlined,
              color: AppColors.emeraldFg,
              count: item.posttest.length,
              lastScore: score.nilaiPosttest,
              onTap: () => _startQuiz(isPretest: false),
            ),
            const SizedBox(height: 12),
            LCard(
              child: Row(
                children: [
                  Icon(Icons.stars_rounded, color: AppColors.amberFg),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${t('Poin dari materi ini', 'Points from this material')}: ${score.totalPoin}',
                      style: lHeading(context, size: 13.5),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.asLecturer) ...[
              const SizedBox(height: 24),
              Text(t('Bank Soal', 'Question Bank'),
                  style: lHeading(context, size: 16)),
              const SizedBox(height: 2),
              Text(
                t('Kunci jawaban ditandai hijau, lengkap dengan pembahasannya.',
                    'Answer keys are marked green, with explanations.'),
                style: lBody(context, size: 12.5),
              ),
              const SizedBox(height: 8),
              _questionBank(
                title: 'Pretest',
                list: item.pretest,
                isPretest: true,
                color: AppColors.tealFg,
              ),
              const SizedBox(height: 8),
              _questionBank(
                title: 'Posttest',
                list: item.posttest,
                isPretest: false,
                color: AppColors.emeraldFg,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Tugas per materi ────────────────────────────────────────────────────────

/// Disimpan di memori (hilang jika aplikasi di-refresh).
class TugasMateri {
  final String instruksi;
  final XFile file;

  const TugasMateri({required this.instruksi, required this.file});

  static final Map<MateriItem, TugasMateri> semua = {};
}

class _TugasCard extends StatefulWidget {
  final MateriItem item;
  final TechfiyController? controller;
  final bool asLecturer;

  const _TugasCard({
    required this.item,
    required this.controller,
    required this.asLecturer,
  });

  @override
  State<_TugasCard> createState() => _TugasCardState();
}

class _TugasCardState extends State<_TugasCard> {
  final _instruksi = TextEditingController();
  XFile? _file;

  String t(String id, String en) => widget.controller?.t(id, en) ?? id;

  @override
  void initState() {
    super.initState();
    final tugas = TugasMateri.semua[widget.item];
    _instruksi.text = tugas?.instruksi ?? '';
    _file = tugas?.file;
  }

  @override
  void dispose() {
    _instruksi.dispose();
    super.dispose();
  }

  Future<void> _pilihFile() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (!mounted || file == null) return;
    setState(() => _file = file);
  }

  void _upload() {
    final file = _file;
    if (file == null) return;
    setState(() {
      TugasMateri.semua[widget.item] =
          TugasMateri(instruksi: _instruksi.text.trim(), file: file);
    });
    showLSnack(context, t('Materi sudah di-upload.', 'Material uploaded.'));
  }

  @override
  Widget build(BuildContext context) {
    final tugas = TugasMateri.semua[widget.item];
    if (!widget.asLecturer && tugas == null) return const SizedBox.shrink();

    return LCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('Tugas', 'Assignment'), style: lHeading(context, size: 16)),
          const SizedBox(height: 10),
          if (widget.asLecturer) ...[
            TextField(
              controller: _instruksi,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: t('Instruksi tugas', 'Instructions'),
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _pilihFile,
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(_file?.name ??
                  t('Upload File Tugas', 'Choose assignment image')),
            ),
            const SizedBox(height: 10),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: _file == null ? null : _upload,
              child: Text(t('Upload Tugas', 'Upload Assignment')),
            ),
          ] else if (tugas != null) ...[
            Text(tugas.instruksi, style: lBody(context, size: 14)),
            const SizedBox(height: 10),
            FutureBuilder(
              future: tugas.file.readAsBytes(),
              builder: (_, snapshot) {
                final bytes = snapshot.data;
                if (bytes == null) return const SizedBox.shrink();
                return Image.memory(bytes, height: 240, fit: BoxFit.contain);
              },
            ),
          ],
          if (tugas != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 18, color: AppColors.emeraldFg),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    t('Materi sudah di-upload', 'Material uploaded'),
                    style: lHeading(context,
                        size: 13, color: AppColors.emeraldFg),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Dialog tambah soal ──────────────────────────────────────────────────────

class _QuestionDialog extends StatefulWidget {
  final TechfiyController? controller;

  const _QuestionDialog({this.controller});

  @override
  State<_QuestionDialog> createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<_QuestionDialog> {
  final _question = TextEditingController();
  final _options = List.generate(4, (_) => TextEditingController());
  final _explanation = TextEditingController();
  int _correct = 0;
  String? _error;

  String t(String id, String en) => widget.controller?.t(id, en) ?? id;

  @override
  void dispose() {
    _question.dispose();
    for (final o in _options) {
      o.dispose();
    }
    _explanation.dispose();
    super.dispose();
  }

  void _save() {
    final opts = _options.map((o) => o.text.trim()).toList();
    if (_question.text.trim().isEmpty ||
        opts.any((o) => o.isEmpty) ||
        _explanation.text.trim().isEmpty) {
      setState(() => _error = t(
        'Isi pertanyaan, keempat pilihan, dan pembahasan.',
        'Fill in the question, all four options and the explanation.',
      ));
      return;
    }
    Navigator.of(context).pop(
      MateriQuestion(
        question: _question.text.trim(),
        options: opts,
        answer: _correct,
        explanation: _explanation.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );

    return AlertDialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(t('Tambah Soal', 'Add Question'), style: lHeading(context)),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _question,
                autofocus: true,
                minLines: 2,
                maxLines: 4,
                decoration: deco(t('Pertanyaan', 'Question')),
              ),
              const SizedBox(height: 12),
              Text(
                t('Pilihan jawaban (tandai yang benar)',
                    'Options (mark the correct one)'),
                style: lBody(context, size: 12.5),
              ),
              const SizedBox(height: 6),
              ...List.generate(4, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => setState(() => _correct = i),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            _correct == i
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: _correct == i ? AppColors.emeraldFg : p.sub,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _options[i],
                          decoration:
                          deco('${t('Pilihan', 'Option')} ${String.fromCharCode(65 + i)}'),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 4),
              TextField(
                controller: _explanation,
                minLines: 2,
                maxLines: 4,
                decoration: deco(t('Pembahasan', 'Explanation')),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!,
                    style: lBody(context, size: 12, color: AppColors.roseFg)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t('Batal', 'Cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: _save,
          child: Text(t('Simpan', 'Save')),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  HALAMAN KUIS: jawab → kumpulkan → skor + pembahasan
// ════════════════════════════════════════════════════════════════════════════

class MateriQuizResult {
  final int score;
  final int correct;
  final int total;

  const MateriQuizResult({
    required this.score,
    required this.correct,
    required this.total,
  });
}

class MateriQuizPage extends StatefulWidget {
  final String title;
  final List<MateriQuestion> questions;
  final TechfiyController? controller;

  const MateriQuizPage({
    super.key,
    required this.title,
    required this.questions,
    this.controller,
  });

  @override
  State<MateriQuizPage> createState() => _MateriQuizPageState();
}

class _MateriQuizPageState extends State<MateriQuizPage> {
  late final List<int?> _answers;
  bool _submitted = false;

  String t(String id, String en) => widget.controller?.t(id, en) ?? id;

  @override
  void initState() {
    super.initState();
    _answers = List<int?>.filled(widget.questions.length, null);
  }

  int get _answered => _answers.where((a) => a != null).length;

  int get _correctCount {
    var n = 0;
    for (var i = 0; i < widget.questions.length; i++) {
      if (_answers[i] == widget.questions[i].answer) n++;
    }
    return n;
  }

  int get _score => widget.questions.isEmpty
      ? 0
      : (_correctCount * 100 / widget.questions.length).round();

  void _submit() {
    if (_answered < widget.questions.length) {
      showLSnack(
        context,
        t('Jawab semua pertanyaan terlebih dahulu.',
            'Please answer all questions first.'),
      );
      return;
    }
    setState(() => _submitted = true);
  }

  void _finish() {
    Navigator.of(context).pop(
      MateriQuizResult(
        score: _score,
        correct: _correctCount,
        total: widget.questions.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);
    final total = widget.questions.length;

    return Scaffold(
      backgroundColor: p.canvas,
      appBar: AppBar(
        backgroundColor: p.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(widget.title, style: lHeading(context, size: 15)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: p.border),
        ),
      ),
      body: LPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_submitted) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : _answered / total,
                  minHeight: 8,
                  color: AppColors.primary,
                  backgroundColor: p.border,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t('$_answered dari $total soal dijawab',
                    '$_answered of $total questions answered'),
                style: lBody(context),
              ),
            ] else ...[
              LCard(
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          size: 44, color: AppColors.amberFg),
                      const SizedBox(height: 6),
                      Text(t('Hasil Evaluasi', 'Evaluation Result'),
                          style: lHeading(context, size: 17)),
                      const SizedBox(height: 4),
                      Text(
                        '$_score / 100',
                        style: lHeading(context, size: 36, color: p.accent),
                      ),
                      Text(
                        t('$_correctCount benar dari $total soal',
                            '$_correctCount correct out of $total questions'),
                        style: lBody(context),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(t('Pembahasan Jawaban', 'Answer Explanations'),
                  style: lHeading(context, size: 16)),
            ],
            const SizedBox(height: 12),
            ...List.generate(total, (index) {
              final q = widget.questions[index];
              final selected = _answers[index];
              final isRight = selected == q.answer;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${t('Soal', 'Question')} ${index + 1}',
                        style: lHeading(context, size: 12.5, color: p.accent),
                      ),
                      const SizedBox(height: 6),
                      Text(q.question, style: lHeading(context, size: 14.5)),
                      const SizedBox(height: 10),
                      ...List.generate(q.options.length, (o) {
                        final correct = o == q.answer;
                        final picked = selected == o;
                        final Color border = _submitted && correct
                            ? AppColors.emeraldFg
                            : _submitted && picked
                            ? AppColors.roseFg
                            : (picked ? AppColors.primary : p.border);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Material(
                            color: picked && !_submitted
                                ? AppColors.primary.withValues(alpha: 0.08)
                                : Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: border,
                                width: _submitted && (correct || picked) ? 1.6 : 1,
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: _submitted
                                  ? null
                                  : () => setState(() => _answers[index] = o),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      picked
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      size: 20,
                                      color: picked ? border : p.sub,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        q.options[o],
                                        style: lBody(context,
                                            size: 13.5, color: p.title),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      if (_submitted) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              isRight
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              size: 18,
                              color: isRight
                                  ? AppColors.emeraldFg
                                  : AppColors.roseFg,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isRight
                                  ? t('Jawaban benar', 'Correct')
                                  : t('Jawaban belum tepat', 'Not quite right'),
                              style: lHeading(
                                context,
                                size: 13,
                                color: isRight
                                    ? AppColors.emeraldFg
                                    : AppColors.roseFg,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${t('Jawaban benar', 'Correct answer')}: ${q.options[q.answer]}',
                          style: lBody(context,
                              size: 13,
                              color: p.title,
                              weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: p.surfaceMuted,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${t('Pembahasan', 'Explanation')}: ${q.explanation}',
                            style: lBody(context, size: 12.5, color: p.title)
                                .copyWith(height: 1.45),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _submitted ? _finish : _submit,
                icon: Icon(_submitted ? Icons.check_rounded : Icons.send_rounded),
                label: Text(
                  _submitted
                      ? t('Simpan Nilai dan Selesai', 'Save Score & Finish')
                      : t('Kumpulkan Jawaban', 'Submit Answers'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}