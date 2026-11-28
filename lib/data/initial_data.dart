import '../models/activity_log.dart';
import '../models/course_module.dart';
import '../models/discussion_item.dart';
import '../models/user_profile.dart';

class InitialTechfiyData {
  static UserProfile defaultUser() {
    return const UserProfile(
      id: 'user_alimiana_rizka_pratama',
      name: 'Alimiana Rizka Pratama',
      role: AppRole.mahasiswa,
      xp: 275,
    );
  }

  static List<CourseChapter> chapters() {
    return [
      CourseChapter(
        id: 'ch_1',
        chapterNumber: 1,
        titleId: 'Pemrograman Berorientasi Objek - Bab 1: Konsep Dasar PBO',
        titleEn: 'Object-Oriented Programming - Chapter 1: OOP Fundamentals',
        topics: [
          LessonTopic(
            id: 't_1_1',
            titleId: 'Bab 1 - Konsep Dasar PBO',
            titleEn: 'Chapter 1 - OOP Fundamentals',
            summaryId: 'Memahami paradigma objek, enkapsulasi, pewarisan, dan polimorfisme sebagai fondasi.',
            summaryEn: 'Understanding objects, encapsulation, inheritance, and polymorphism as foundations.',
            contentId: 'Materi Bab 1 membahas konsep dasar Pemrograman Berorientasi Objek secara berurutan sebelum merancang kelas, atribut, method, dan konstruktor di bab berikutnya.',
            contentEn: 'Chapter 1 covers OOP fundamentals sequentially before designing classes, attributes, methods, and constructors in the next chapter.',
            isCompleted: true,
          ),
          LessonTopic(
            id: 't_1_2',
            titleId: 'Alur Objek & Interaksi Sistem',
            titleEn: 'Object Flow & System Interaction',
            summaryId: 'Menghubungkan konsep objek dengan alur kerja program sehari-hari.',
            summaryEn:
                'Connecting object concepts with everyday program workflows.',
            contentId: 'Setelah konsep dasar dipahami, bagian ini menjelaskan bagaimana objek saling berkomunikasi dan menjaga konsistensi data.',
            contentEn: 'After grasping basic concepts, this section explains how objects communicate and keep data consistent.',
            isCompleted: true,
          ),
        ],
      ),
      CourseChapter(
        id: 'ch_2',
        chapterNumber: 2,
        titleId: 'Pemrograman Berorientasi Objek - Bab 2: Atribut, Method, dan Konstruktor',
        titleEn: 'Object-Oriented Programming - Chapter 2: Attributes, Methods, and Constructors',
        topics: [
          LessonTopic(
            id: 't_2_1',
            titleId: 'Bab 2 - Atribut, Method, dan Konstruktor',
            titleEn: 'Chapter 2 - Attributes, Methods, and Constructors',
            summaryId: 'Menyusun properti/atribut kelas, perilaku/method, serta inisialisasi objek lewat konstruktor.',
            summaryEn: 'Structuring class attributes, behavior methods, and object initialization via constructors.',
            contentId: 'Melanjutkan Bab 1, Bab 2 menguraikan cara mendefinisikan atribut, menulis method yang terarah, dan mengatur konstruktor agar objek siap dipakai dengan valid.',
            contentEn: 'Continuing from Chapter 1, Chapter 2 details defining attributes, writing focused methods, and setting constructors so objects initialize cleanly.',
            isCompleted: false,
          ),
          LessonTopic(
            id: 't_2_2',
            titleId: 'Relasi Kelas & Enkapsulasi Lanjutan',
            titleEn: 'Class Relationships & Encapsulation',
            summaryId: 'Menghubungkan antar-kelas serta membatasi akses data sensitif secara aman.',
            summaryEn: 'Linking classes and protecting internal state safely.',
            contentId: 'Sebagai lanjutan penyusunan kelas dan konstruktor, bagian ini menata relasi antar-kelas dan akses data agar struktur kode tetap rapi.',
            contentEn: 'Following class and constructor setup, this section organizes class relationships and data access to keep code structured.',
            isCompleted: false,
          ),
        ],
      ),
      CourseChapter(
        id: 'ch_3',
        chapterNumber: 3,
        titleId:
            'Pemrograman Berorientasi Objek - Bab 3: Pewarisan & Polimorfisme',
        titleEn: 'Object-Oriented Programming - Chapter 3: Inheritance & Polymorphism',
        topics: [
          LessonTopic(
            id: 't_3_1',
            titleId: 'Bab 3 - Pewarisan (Inheritance) Berurutan',
            titleEn: 'Chapter 3 - Sequential Inheritance',
            summaryId: 'Menurunkan atribut dan method dari kelas induk ke kelas turunan secara bertahap.',
            summaryEn: 'Deriving attributes and methods from parent to child classes step by step.',
            contentId: 'Dengan fondasi konsep (Bab 1) serta atribut, method, dan konstruktor (Bab 2), Bab 3 membahas pewarisan kelas secara terstruktur.',
            contentEn: 'Building on concepts (Chapter 1) and attributes, methods, and constructors (Chapter 2), Chapter 3 covers structured class inheritance.',
            isCompleted: false,
          ),
          LessonTopic(
            id: 't_3_2',
            titleId: 'Bab 3 - Polimorfisme & Evaluasi Penerapan',
            titleEn: 'Chapter 3 - Polymorphism & Applied Review',
            summaryId: 'Menerapkan banyak bentuk perilaku pada tipe yang sama serta meninjau kesiapan evaluasi.',
            summaryEn: 'Applying polymorphic behavior across shared types and reviewing assessment readiness.',
            contentId: 'Menutup urutan pembelajaran inti dengan penerapan polimorfisme dan evaluasi pemahaman dari Bab 1 hingga Bab 3.',
            contentEn: 'Concluding the core learning sequence with polymorphism and a review from Chapter 1 to Chapter 3.',
            isCompleted: false,
          ),
        ],
      ),
    ];
  }

  static List<DiscussionPost> discussions() {
    return [
      const DiscussionPost(
        id: 'disc_init_1',
        authorName: 'Dosen Pengampu',
        authorRoleLabel: 'Dosen',
        title: 'Urutan Belajar Bab 1 ke Bab 2 (Konsep PBO -> Atribut, Method, Konstruktor)',
        message: 'Pastikan pahami konsep dasar PBO di Bab 1 dulu sebelum menyusun atribut, method, dan konstruktor di Bab 2 agar struktur kelas lebih matang.',
        createdAtLabel: 'Hari ini, 08:00',
        replies: [
          DiscussionReply(
            id: 'rep_init_1',
            authorName: 'Alimiana Rizka Pratama',
            authorRoleLabel: 'Mahasiswa',
            message: 'Siap Pak/Bu, alurnya jadi lebih jelas saat mulai dari konsep dasar lalu ke atribut, method, dan konstruktor.',
            createdAtLabel: 'Hari ini, 08:15',
          ),
        ],
      ),
    ];
  }

  static List<ActivityLog> activities() {
    return [
      const ActivityLog(
        id: 'act_pbo_1',
        type: ActivityType.lessonCompleted,
        titleId: 'Presensi QR - Presensi QR - Pertemuan 15 (+10 XP)',
        titleEn: 'QR Attendance - QR Attendance - Session 15 (+10 XP)',
        timestampLabel: 'Pemrograman Berorientasi Objek • Hari ini, 02:08',
      ),
      const ActivityLog(
        id: 'act_pbo_2',
        type: ActivityType.lessonCompleted,
        titleId: 'Video Belajar - Bab 1 - Konsep Dasar PBO (+30 XP)',
        titleEn: 'Learning Video - Chapter 1 - OOP Fundamentals (+30 XP)',
        timestampLabel: 'Pemrograman Berorientasi Objek • Hari ini, 00:49',
      ),
      const ActivityLog(
        id: 'act_pbo_3',
        type: ActivityType.lessonCompleted,
        titleId:
            'Modul Ajar - Bab 2 - Atribut, Method, dan Konstruktor (+25 XP)',
        titleEn: 'Teaching Module - Chapter 2 - Attributes, Methods, and Constructors (+25 XP)',
        timestampLabel: 'Pemrograman Berorientasi Objek • Hari ini, 00:48',
      ),
      const ActivityLog(
        id: 'act_gen_1',
        type: ActivityType.profileUpdated,
        titleId: 'Manual Book - Membuka Manual Book (+10 XP)',
        titleEn: 'Manual Book - Opened Manual Book (+10 XP)',
        timestampLabel: 'Aktivitas Umum • Hari ini, 01:07',
      ),
      const ActivityLog(
        id: 'act_gen_2',
        type: ActivityType.profileUpdated,
        titleId: 'Jadwal Pelajaran - Membuka Jadwal Pelajaran (+10 XP)',
        titleEn: 'Class Schedule - Opened Class Schedule (+10 XP)',
        timestampLabel: 'Aktivitas Umum • Hari ini, 00:49',
      ),
    ];
  }
}
