/// Data materi Techify (BAB -> materi -> pretest/posttest) yang dikelola dosen.
/// Disimpan sementara selama aplikasi berjalan (in-memory), sama seperti
/// LecturerData.
class MateriQuestion {
  String question;
  List<String> options;
  int answer;
  String explanation;

  MateriQuestion({
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });
}

/// Nilai & poin satu pengguna (dosen = pratinjau, mahasiswa = nilai asli)
/// untuk satu materi.
class MateriScore {
  int? nilaiPretest;
  int? nilaiPosttest;
  int poinPretest = 0;
  int poinPosttest = 0;
  bool pretestSudahDapatPoin = false;
  bool posttestSudahDapatPoin = false;

  int get totalPoin => poinPretest + poinPosttest;
}

class MateriItem {
  String judul;
  String deskripsi;
  String isi;
  String durasi;
  String kategori;
  final List<MateriQuestion> pretest;
  final List<MateriQuestion> posttest;

  /// Nilai pratinjau dosen.
  final MateriScore dosenScore = MateriScore();

  /// Nilai pengerjaan di sisi mahasiswa.
  final MateriScore mahasiswaScore = MateriScore();

  MateriItem({
    required this.judul,
    required this.deskripsi,
    required this.isi,
    required this.durasi,
    required this.kategori,
    required this.pretest,
    required this.posttest,
  });

  MateriScore scoreFor({required bool asLecturer}) =>
      asLecturer ? dosenScore : mahasiswaScore;

  static String scoreText(int? v) => v == null ? 'Belum dikerjakan' : '$v/100';
}

class MateriBab {
  String judul;
  String deskripsi;
  final List<MateriItem> materi;

  MateriBab({
    required this.judul,
    required this.deskripsi,
    required this.materi,
  });
}

class MateriStore {
  MateriStore._();

  static final List<MateriBab> babs = _varyAnswers(_seed());

  static int get totalMateri =>
      babs.fold(0, (sum, b) => sum + b.materi.length);

  static int get totalSoal => babs.fold(
    0,
        (sum, b) =>
    sum +
        b.materi.fold(0, (s, m) => s + m.pretest.length + m.posttest.length),
  );

  static int totalPoin({required bool asLecturer}) => babs.fold(
    0,
        (sum, b) =>
    sum +
        b.materi.fold(
          0,
              (s, m) => s + m.scoreFor(asLecturer: asLecturer).totalPoin,
        ),
  );

  /// Kunci jawaban pada data awal selalu di pilihan pertama. Di sini pilihan
  /// diputar secara tetap (deterministik) supaya kunci tersebar A/B/C/D.
  static List<MateriBab> _varyAnswers(List<MateriBab> source) {
    var n = 0;
    for (final bab in source) {
      for (final m in bab.materi) {
        for (final q in [...m.pretest, ...m.posttest]) {
          final len = q.options.length;
          if (len < 2) continue;
          final shift = n % len;
          n++;
          if (shift == 0) continue;
          final rotated = <String>[
            for (var i = 0; i < len; i++) q.options[(i - shift + len) % len],
          ];
          q.answer = (q.answer + shift) % len;
          q.options = rotated;
        }
      }
    }
    return source;
  }

  static List<MateriBab> _seed() => [
    MateriBab(
      judul: 'BAB 1 – Pengantar Teknologi Informasi',
      deskripsi: 'Dasar teknologi informasi',
      materi: [
        MateriItem(
          judul: 'Pengantar Teknologi Informasi',
          deskripsi: 'Mengenal konsep dasar teknologi informasi dan penerapannya.',
          isi: 'Teknologi informasi adalah teknologi yang digunakan untuk '
              'mengolah, menyimpan, memperoleh, dan menyebarkan informasi. '
              'Komponen utamanya meliputi perangkat keras, perangkat lunak, '
              'data, jaringan, dan pengguna.',
          durasi: '20 menit',
          kategori: 'Dasar',
          pretest: [
            MateriQuestion(
              question: 'Apa tujuan utama teknologi informasi?',
              options: [
                'Mengolah dan menyebarkan informasi',
                'Menggantikan seluruh pekerjaan manusia',
                'Membuat perangkat menjadi lebih besar',
                'Menghapus seluruh data',
              ],
              answer: 0,
              explanation:
              'Teknologi informasi membantu mengolah, menyimpan, memperoleh, '
                  'dan menyebarkan informasi agar dapat digunakan.',
            ),
            MateriQuestion(
              question: 'Manakah yang termasuk komponen teknologi informasi?',
              options: ['Data', 'Cat tembok', 'Perabot rumah', 'Bahan bangunan'],
              answer: 0,
              explanation:
              'Data merupakan salah satu komponen penting yang diproses '
                  'menjadi informasi.',
            ),
            MateriQuestion(
              question: 'Perangkat yang digunakan untuk menghubungkan komputer '
                  'dalam jaringan disebut bagian dari ...',
              options: ['Teknologi jaringan', 'Alat tulis', 'Perabot', 'Pakaian'],
              answer: 0,
              explanation:
              'Teknologi jaringan memungkinkan perangkat saling terhubung '
                  'dan bertukar data.',
            ),
            MateriQuestion(
              question: 'Informasi yang baik seharusnya ...',
              options: [
                'Akurat dan relevan',
                'Selalu dirahasiakan dari pengguna',
                'Tidak memiliki sumber',
                'Sulit dipahami',
              ],
              answer: 0,
              explanation:
              'Informasi sebaiknya akurat, relevan, dan mudah dipahami '
                  'oleh orang yang membutuhkannya.',
            ),
            MateriQuestion(
              question: 'Orang yang menggunakan dan mengelola sistem informasi '
                  'termasuk komponen ...',
              options: ['Brainware/pengguna', 'Hardware', 'Kabel', 'Monitor'],
              answer: 0,
              explanation:
              'Brainware adalah manusia yang menggunakan, mengelola, atau '
                  'mengembangkan sistem komputer.',
            ),
          ],
          posttest: [
            MateriQuestion(
              question: 'Teknologi informasi mencakup kegiatan ...',
              options: [
                'Mengolah, menyimpan, dan menyebarkan informasi',
                'Hanya mengetik dokumen',
                'Hanya memperbaiki monitor',
                'Mencetak kertas saja',
              ],
              answer: 0,
              explanation:
              'Ruang lingkup teknologi informasi mencakup pengolahan, '
                  'penyimpanan, pengambilan, dan penyebaran informasi.',
            ),
            MateriQuestion(
              question: 'Contoh data yang dapat diolah menjadi informasi adalah ...',
              options: [
                'Daftar nilai mahasiswa',
                'Warna dinding kelas',
                'Bentuk meja',
                'Ukuran pintu',
              ],
              answer: 0,
              explanation:
              'Daftar nilai merupakan data. Setelah diolah, data tersebut '
                  'dapat menjadi informasi tentang hasil belajar.',
            ),
            MateriQuestion(
              question: 'Perangkat lunak dalam sistem komputer disebut juga ...',
              options: ['Software', 'Hardware', 'Brainware', 'Output'],
              answer: 0,
              explanation:
              'Software adalah program atau instruksi yang dijalankan '
                  'oleh komputer.',
            ),
            MateriQuestion(
              question: 'Manfaat jaringan komputer adalah ...',
              options: [
                'Memudahkan pertukaran data',
                'Menghilangkan kebutuhan listrik',
                'Membuat komputer tidak perlu sistem operasi',
                'Menghapus semua virus secara otomatis',
              ],
              answer: 0,
              explanation:
              'Jaringan komputer memungkinkan perangkat bertukar data '
                  'dan berbagi sumber daya.',
            ),
            MateriQuestion(
              question: 'Pihak yang mengoperasikan sistem komputer disebut ...',
              options: ['Brainware', 'Hardware', 'Firmware', 'Freeware'],
              answer: 0,
              explanation:
              'Brainware adalah pengguna atau manusia yang berinteraksi '
                  'dengan sistem komputer.',
            ),
          ],
        )
      ],
    ),
    MateriBab(
      judul: 'BAB 2 – Pengenalan Perangkat Keras',
      deskripsi: 'Komponen fisik komputer',
      materi: [
        MateriItem(
          judul: 'Pengenalan Perangkat Keras',
          deskripsi: 'Memahami komponen fisik pada komputer.',
          isi: 'Perangkat keras merupakan bagian komputer yang dapat dilihat '
              'dan disentuh. Contohnya prosesor, RAM, motherboard, penyimpanan, '
              'monitor, keyboard, dan mouse.',
          durasi: '25 menit',
          kategori: 'Komputer',
          pretest: [
            MateriQuestion(
              question: 'Perangkat keras komputer disebut juga ...',
              options: ['Hardware', 'Software', 'Brainware', 'Malware'],
              answer: 0,
              explanation:
              'Hardware adalah komponen fisik komputer yang dapat dilihat '
                  'dan disentuh.',
            ),
            MateriQuestion(
              question: 'Komponen yang menjadi pusat pemrosesan instruksi adalah ...',
              options: ['Prosesor', 'Monitor', 'Keyboard', 'Speaker'],
              answer: 0,
              explanation:
              'Prosesor atau CPU menjalankan instruksi dan memproses data.',
            ),
            MateriQuestion(
              question: 'RAM berfungsi untuk ...',
              options: [
                'Menyimpan data sementara saat komputer bekerja',
                'Menampilkan gambar',
                'Mencetak dokumen',
                'Mengeluarkan suara',
              ],
              answer: 0,
              explanation:
              'RAM menyimpan data sementara yang sedang digunakan program. '
                  'Isinya umumnya hilang ketika komputer dimatikan.',
            ),
            MateriQuestion(
              question: 'Perangkat untuk memasukkan teks adalah ...',
              options: ['Keyboard', 'Monitor', 'Printer', 'Speaker'],
              answer: 0,
              explanation:
              'Keyboard merupakan perangkat input untuk memasukkan huruf, '
                  'angka, dan perintah.',
            ),
            MateriQuestion(
              question: 'Contoh perangkat output adalah ...',
              options: ['Monitor', 'Mouse', 'Keyboard', 'Scanner'],
              answer: 0,
              explanation:
              'Monitor menampilkan hasil pemrosesan komputer sehingga '
                  'termasuk perangkat output.',
            ),
          ],
          posttest: [
            MateriQuestion(
              question: 'Motherboard berfungsi sebagai ...',
              options: [
                'Papan utama penghubung komponen komputer',
                'Alat untuk mencetak',
                'Alat untuk merekam suara',
                'Tempat menampilkan gambar',
              ],
              answer: 0,
              explanation:
              'Motherboard menghubungkan berbagai komponen agar dapat '
                  'berkomunikasi dan bekerja bersama.',
            ),
            MateriQuestion(
              question: 'Perangkat yang digunakan untuk menggerakkan pointer ...',
              options: ['Mouse', 'Printer', 'Speaker', 'Proyektor'],
              answer: 0,
              explanation:
              'Mouse merupakan perangkat input untuk mengendalikan pointer '
                  'pada layar.',
            ),
            MateriQuestion(
              question: 'SSD dan hard disk termasuk perangkat ...',
              options: ['Penyimpanan', 'Input suara', 'Output gambar', 'Jaringan'],
              answer: 0,
              explanation:
              'SSD dan hard disk menyimpan sistem operasi, aplikasi, '
                  'serta file pengguna.',
            ),
            MateriQuestion(
              question: 'Perangkat untuk menghasilkan keluaran berupa cetakan ...',
              options: ['Printer', 'Mouse', 'RAM', 'Prosesor'],
              answer: 0,
              explanation:
              'Printer menghasilkan output dalam bentuk cetak pada kertas.',
            ),
            MateriQuestion(
              question: 'Komponen yang menyuplai daya listrik ke komputer adalah ...',
              options: ['Power Supply', 'Keyboard', 'Monitor', 'Touchpad'],
              answer: 0,
              explanation:
              'Power Supply Unit (PSU) mengubah dan menyalurkan daya listrik '
                  'ke komponen komputer.',
            ),
          ],
        )
      ],
    ),
    MateriBab(
      judul: 'BAB 3 – Pengenalan Perangkat Lunak',
      deskripsi: 'Sistem operasi dan aplikasi',
      materi: [
        MateriItem(
          judul: 'Pengenalan Perangkat Lunak',
          deskripsi: 'Mempelajari sistem operasi dan aplikasi.',
          isi: 'Perangkat lunak adalah sekumpulan instruksi yang menjalankan '
              'fungsi tertentu pada komputer. Contohnya sistem operasi, '
              'aplikasi pengolah kata, peramban, dan aplikasi pembelajaran.',
          durasi: '30 menit',
          kategori: 'Komputer',
          pretest: [
            MateriQuestion(
              question: 'Perangkat lunak komputer disebut ...',
              options: ['Software', 'Hardware', 'Brainware', 'Motherboard'],
              answer: 0,
              explanation:
              'Software adalah program atau sekumpulan instruksi untuk '
                  'menjalankan tugas pada komputer.',
            ),
            MateriQuestion(
              question: 'Manakah contoh sistem operasi?',
              options: ['Windows', 'Keyboard', 'Monitor', 'Flashdisk'],
              answer: 0,
              explanation:
              'Windows merupakan sistem operasi yang mengelola perangkat '
                  'keras dan perangkat lunak komputer.',
            ),
            MateriQuestion(
              question: 'Aplikasi pengolah kata digunakan untuk ...',
              options: [
                'Membuat dan mengedit dokumen teks',
                'Mendinginkan prosesor',
                'Menghubungkan kabel jaringan',
                'Membersihkan layar',
              ],
              answer: 0,
              explanation:
              'Aplikasi pengolah kata digunakan untuk membuat, mengubah, '
                  'dan memformat dokumen teks.',
            ),
            MateriQuestion(
              question: 'Peramban atau browser digunakan untuk ...',
              options: [
                'Mengakses halaman web',
                'Mengatur suhu ruangan',
                'Mengisi daya baterai',
                'Mencetak secara langsung',
              ],
              answer: 0,
              explanation:
              'Browser adalah aplikasi untuk membuka dan menjelajahi '
                  'halaman web di internet.',
            ),
            MateriQuestion(
              question: 'Program berbahaya yang dapat mengganggu komputer disebut ...',
              options: ['Malware', 'Freeware', 'Driver', 'Spreadsheet'],
              answer: 0,
              explanation:
              'Malware adalah perangkat lunak berbahaya yang dirancang '
                  'untuk mengganggu, merusak, atau menyalahgunakan sistem.',
            ),
          ],
          posttest: [
            MateriQuestion(
              question: 'Fungsi utama sistem operasi adalah ...',
              options: [
                'Mengelola sumber daya komputer',
                'Menggantikan perangkat keras',
                'Mencetak semua file',
                'Menyediakan listrik',
              ],
              answer: 0,
              explanation:
              'Sistem operasi mengatur prosesor, memori, penyimpanan, '
                  'perangkat, dan aplikasi.',
            ),
            MateriQuestion(
              question: 'Contoh aplikasi untuk membuat presentasi adalah ...',
              options: ['PowerPoint', 'Calculator', 'Notepad', 'Paint saja'],
              answer: 0,
              explanation:
              'PowerPoint merupakan aplikasi presentasi untuk menyusun '
                  'materi dalam bentuk slide.',
            ),
            MateriQuestion(
              question: 'Aplikasi spreadsheet umumnya digunakan untuk ...',
              options: [
                'Mengolah data tabel dan perhitungan',
                'Mengedit suara saja',
                'Mengendalikan kipas',
                'Memindai jaringan fisik',
              ],
              answer: 0,
              explanation:
              'Spreadsheet seperti Excel membantu mengolah tabel, angka, '
                  'rumus, dan grafik.',
            ),
            MateriQuestion(
              question: 'Driver perangkat berfungsi untuk ...',
              options: [
                'Membantu sistem operasi berkomunikasi dengan perangkat',
                'Menghapus sistem operasi',
                'Mengganti fungsi prosesor',
                'Membuat dokumen teks',
              ],
              answer: 0,
              explanation:
              'Driver menjadi penghubung perangkat keras dengan sistem '
                  'operasi agar perangkat dikenali dan dapat digunakan.',
            ),
            MateriQuestion(
              question: 'Pembaruan perangkat lunak penting karena dapat ...',
              options: [
                'Memperbaiki bug dan meningkatkan keamanan',
                'Selalu menghapus seluruh dokumen',
                'Membuat komputer tidak membutuhkan RAM',
                'Mengubah monitor menjadi printer',
              ],
              answer: 0,
              explanation:
              'Pembaruan dapat memperbaiki kesalahan, menutup celah keamanan, '
                  'dan meningkatkan kompatibilitas.',
            ),
          ],
        )
      ],
    ),
  ];
}
