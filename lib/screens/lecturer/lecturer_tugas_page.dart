import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/lecturer_data.dart';
import '../../data/materi_data.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';
import 'lecturer_materi_screen.dart' show MateriDetailPage;
import 'lecturer_widgets.dart';

/// Tugas satu bab. Disimpan di memori (hilang jika aplikasi dimulai ulang).
class Tugas {
  final String instruksi;
  final XFile file;

  const Tugas({required this.instruksi, required this.file});

  static final Map<String, Tugas> semua = {};
}

/// Materi + pretest/posttest tiap bab yang dikirim ke halaman mahasiswa.
class MateriBabKelas {
  static final Map<String, MateriItem> _items = {};

  /// Kunci berbentuk "KODE|nomor". Soal awal diambil dari kurikulum.
  static MateriItem item(String key, String title, String summary) {
    return _items.putIfAbsent(key, () {
      final pretest = <MateriQuestion>[];
      final posttest = <MateriQuestion>[];
      var isi = summary;
      var durasi = '-';
      for (final cls in LecturerData.classes) {
        for (final ch in cls.course.chapters) {
          if ('${cls.code}|${ch.number}' != key) continue;
          isi = ch.contentId;
          durasi = '${ch.readMinutes} menit';
          for (final q in ch.pretestQuestions) {
            pretest.add(MateriQuestion(
              question: q.questionId,
              options: List<String>.of(q.optionsId),
              answer: q.correctIndex,
              explanation: q.explanationId,
            ));
          }
          for (final q in ch.posttestQuestions) {
            posttest.add(MateriQuestion(
              question: q.questionId,
              options: List<String>.of(q.optionsId),
              answer: q.correctIndex,
              explanation: q.explanationId,
            ));
          }
        }
      }
      return MateriItem(
        judul: title,
        deskripsi: summary,
        isi: isi,
        durasi: durasi,
        kategori: key.split('|').first,
        pretest: pretest,
        posttest: posttest,
      );
    });
  }

  /// Terbitkan atau tarik materi dari halaman mahasiswa.
  static void atur(String key, bool terbit) {
    final materi = _items[key];
    if (materi == null) return;
    final judulBab = 'Kelas ${materi.kategori}';
    final ada = MateriStore.babs.where((b) => b.judul == judulBab);
    final MateriBab bab;
    if (ada.isEmpty) {
      if (!terbit) return;
      bab = MateriBab(
        judul: judulBab,
        deskripsi: 'Materi dari dosen',
        materi: [],
      );
      MateriStore.babs.add(bab);
    } else {
      bab = ada.first;
    }
    bab.materi.remove(materi);
    if (terbit) bab.materi.add(materi);
  }
}

/// Halaman isi bab: baca materi, unggah tugas, lalu terbitkan.
class LecturerTugasPage extends StatefulWidget {
  final TechfiyController controller;
  final String chapterKey;
  final String title;
  final String summary;
  final bool published;
  final ValueChanged<bool> onPublish;

  const LecturerTugasPage({
    super.key,
    required this.controller,
    required this.chapterKey,
    required this.title,
    required this.summary,
    required this.published,
    required this.onPublish,
  });

  @override
  State<LecturerTugasPage> createState() => _LecturerTugasPageState();
}

class _LecturerTugasPageState extends State<LecturerTugasPage> {
  late final TextEditingController _instruksi;
  XFile? _file;
  late bool _published;

  TechfiyController get c => widget.controller;

  MateriItem get _materi => MateriBabKelas.item(
      widget.chapterKey, widget.title, widget.summary);

  /// Pretest, posttest, skor, pembahasan, dan bank soal.
  Future<void> _bukaTes() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MateriDetailPage(
          item: _materi,
          controller: c,
          asLecturer: true,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    final tugas = Tugas.semua[widget.chapterKey];
    _instruksi = TextEditingController(text: tugas?.instruksi ?? '');
    _file = tugas?.file;
    _published = widget.published;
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
    _simpan();
  }

  /// Simpan otomatis setiap file atau instruksi berubah.
  void _simpan() {
    final file = _file;
    if (file == null) return;
    Tugas.semua[widget.chapterKey] =
        Tugas(instruksi: _instruksi.text.trim(), file: file);
  }

  void _setPublished(bool value) {
    _simpan();
    final materi = _materi;
    final instruksi = _instruksi.text.trim();
    materi.deskripsi =
    instruksi.isEmpty ? widget.summary : 'Tugas: $instruksi';
    MateriBabKelas.atur(widget.chapterKey, value);
    widget.onPublish(value);
    setState(() => _published = value);
    showLSnack(
      context,
      value
          ? c.t('Bab diterbitkan.', 'Chapter published.')
          : c.t('Bab dikembalikan ke draf.', 'Chapter moved back to draft.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(c.t('Materi', 'Material'), style: lHeading(context, size: 16)),
          const SizedBox(height: 6),
          Text(widget.summary, style: lBody(context, size: 14)),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _bukaTes,
            icon: const Icon(Icons.quiz_outlined),
            label: Text(
              'Pretest (${_materi.pretest.length}) & '
                  'Posttest (${_materi.posttest.length})',
            ),
          ),
          const SizedBox(height: 24),
          Text(c.t('Tugas', 'Assignment'), style: lHeading(context, size: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: _instruksi,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) => _simpan(),
            decoration: InputDecoration(
              labelText: c.t('Instruksi tugas', 'Instructions'),
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pilihFile,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(_file?.name ?? c.t('Unggah file tugas', 'Upload file')),
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            // Tombol terbit baru aktif setelah file tugas diunggah.
            onPressed: _file == null ? null : () => _setPublished(!_published),
            child: Text(
              _published
                  ? c.t('Batalkan terbit', 'Unpublish')
                  : c.t('Terbitkan', 'Publish'),
            ),
          ),
          if (_file == null) ...[
            const SizedBox(height: 8),
            Text(
              c.t('Unggah file tugas dulu untuk menerbitkan.',
                  'Upload the assignment file before publishing.'),
              textAlign: TextAlign.center,
              style: lBody(context, size: 12),
            ),
          ],
        ],
      ),
    );
  }
}