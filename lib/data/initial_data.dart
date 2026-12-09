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
    final specs =
        <String, List<(String, String, String, String, String, String)>>{
          'PTI-201': [
            (
              'Bab 1: Konsep Dasar PBO',
              'Chapter 1: OOP Fundamentals',
              'Paradigma objek, perbedaan prosedural vs OOP, struktur class, dan instansiasi object.',
              'Object paradigm, procedural vs OOP differences, class structure, and object instantiation.',
              'Pemrograman Berorientasi Objek (PBO) memodelkan perangkat lunak sebagai kumpulan objek yang memiliki state (atribut) dan behavior (method). Pendekatan ini meningkatkan modularitas, pemeliharaan kode, dan skalabilitas aplikasi.',
              'Object-Oriented Programming (OOP) models software as interacting objects combining state (attributes) and behavior (methods), improving modularity and maintainability.',
            ),
            (
              'Bab 2: Atribut, Method, dan Konstruktor',
              'Chapter 2: Attributes, Methods, and Constructors',
              'Deklarasi properti kelas, penulisan method terarah, dan inisialisasi objek lewat konstruktor.',
              'Declaring class properties, writing focused methods, and initializing objects via constructors.',
              'Atribut menyimpan karakteristik data setiap objek, method mendefinisikan operasi yang dapat dilakukan objek, sedangkan konstruktor menjamin seluruh atribut wajib terinisialisasi secara valid saat objek dibuat.',
              'Attributes store object data, methods define operations, and constructors ensure required attributes are validly initialized upon object creation.',
            ),
            (
              'Bab 3: Enkapsulasi & Access Modifier',
              'Chapter 3: Encapsulation & Access Modifiers',
              'Penyembunyian data (data hiding) menggunakan private, protected, public, serta getter/setter.',
              'Data hiding using private, protected, public modifiers, and controlled getter/setter access.',
              'Enkapsulasi melindungi integritas state internal objek dengan membatasi akses langsung dari luar kelas melalui access modifier private dan menyediakan validasi lewat getter serta setter.',
              'Encapsulation protects internal object state by restricting direct external access with private modifiers and validating mutations via getters and setters.',
            ),
            (
              'Bab 4: Pewarisan (Inheritance)',
              'Chapter 4: Inheritance & Code Reusability',
              'Penurunan atribut dan method dari superclass ke subclass menggunakan extends dan super.',
              'Deriving attributes and methods from superclass to subclass using extends and super.',
              'Pewarisan memungkinkan kelas turunan (subclass) mewarisi properti dan perilaku kelas induk (superclass) sehingga mengurangi duplikasi kode dan membentuk hierarki spesialisasi yang logis.',
              'Inheritance lets a subclass reuse properties and behaviors from a superclass, reducing code duplication and modeling clear specialization hierarchies.',
            ),
            (
              'Bab 5: Polimorfisme & Abstraksi',
              'Chapter 5: Polymorphism & Abstraction',
              'Penerapan method overloading, overriding, abstract class, dan interface dalam arsitektur OOP.',
              'Applying method overloading, overriding, abstract classes, and interfaces in OOP architecture.',
              'Polimorfisme memungkinkan satu antarmuka umum merespons secara berbeda sesuai tipe objek konkretnya (overriding/overloading), sementara abstraksi menyembunyikan detail implementasi kompleks lewat abstract class dan interface.',
              'Polymorphism lets a shared interface exhibit type-specific behavior (overriding/overloading), while abstraction hides implementation complexity via abstract classes and interfaces.',
            ),
          ],
          'PTI-204': [
            (
              'Bab 1: Pengantar DBMS & Model Relasional',
              'Chapter 1: Introduction to DBMS & Relational Model',
              'Arsitektur sistem basis data, tabel relasional, primary key, foreign key, dan integritas referensial.',
              'Database system architecture, relational tables, primary keys, foreign keys, and referential integrity.',
              'Database Management System (DBMS) mengelola penyimpanan, keamanan, dan pengambilan data secara terstruktur dalam bentuk relasi (tabel) yang saling terhubung melalui primary key dan foreign key.',
              'A Database Management System (DBMS) manages structured storage, security, and retrieval in relational tables linked via primary and foreign keys.',
            ),
            (
              'Bab 2: Entity-Relationship Diagram (ERD)',
              'Chapter 2: Entity-Relationship Diagram (ERD)',
              'Pemodelan konseptual menggunakan entitas, atribut, relasi, dan kardinalitas (1:1, 1:N, M:N).',
              'Conceptual modeling using entities, attributes, relationships, and cardinality (1:1, 1:N, M:N).',
              'ERD memvisualisasikan kebutuhan data sistem sebelum implementasi tabel fisik, mencakup identifikasi entitas kuat/lemah, atribut kunci, derajat relasi, serta rasio kardinalitas antar-entitas.',
              'ERD visualizes system data requirements before physical table implementation, identifying strong/weak entities, key attributes, and cardinality ratios.',
            ),
            (
              'Bab 3: Normalisasi Basis Data (1NF–3NF)',
              'Chapter 3: Database Normalization (1NF–3NF)',
              'Eliminasi redundansi dan anomali insert, update, delete melalui 1NF, 2NF, dan 3NF.',
              'Eliminating redundancy and insert, update, delete anomalies through 1NF, 2NF, and 3NF.',
              'Normalisasi memecah tabel bermasalah berdasarkan ketergantungan fungsional: 1NF memastikan nilai atomik, 2NF menghilangkan ketergantungan parsial, dan 3NF menghapus ketergantungan transitif.',
              'Normalization decomposes tables using functional dependencies: 1NF enforces atomic values, 2NF removes partial dependencies, and 3NF removes transitive dependencies.',
            ),
            (
              'Bab 4: SQL DDL & DML',
              'Chapter 4: SQL Data Definition & Manipulation',
              'Definisi skema tabel (CREATE, ALTER, DROP) dan manipulasi rekaman (INSERT, UPDATE, DELETE).',
              'Table schema definition (CREATE, ALTER, DROP) and record manipulation (INSERT, UPDATE, DELETE).',
              'Data Definition Language (DDL) membentuk struktur objek basis data beserta constraint-nya, sedangkan Data Manipulation Language (DML) mengelola isi baris data dengan klausa WHERE yang presisi.',
              'Data Definition Language (DDL) defines database structures and constraints, while Data Manipulation Language (DML) manages row data with precise WHERE clauses.',
            ),
            (
              'Bab 5: Kueri SQL Lanjutan & Join',
              'Chapter 5: Advanced SQL Queries & Joins',
              'Penggabungan multitabel (INNER, LEFT, RIGHT JOIN), fungsi agregasi, GROUP BY, dan subquery.',
              'Multi-table joins (INNER, LEFT, RIGHT JOIN), aggregate functions, GROUP BY, and subqueries.',
              'Kueri lanjutan menggabungkan data lintas tabel menggunakan JOIN berdasarkan kecocokan kunci relasi serta meringkas informasi analitis memakai COUNT, SUM, AVG, GROUP BY, dan HAVING.',
              'Advanced queries combine multi-table records using relational JOINs and summarize analytical metrics with COUNT, SUM, AVG, GROUP BY, and HAVING.',
            ),
          ],
          'PTI-302': [
            (
              'Bab 1: Arsitektur Web Modern & Lintas Platform',
              'Chapter 1: Modern Web & Cross-Platform Architecture',
              'Model client-server, protokol HTTP/HTTPS, dan perbandingan pengembangan web serta mobile.',
              'Client-server model, HTTP/HTTPS protocols, and web vs cross-platform mobile architecture.',
              'Aplikasi web dan mobile modern berkomunikasi dengan backend melalui protokol stateless HTTP/HTTPS menggunakan pertukaran data terstruktur untuk menyajikan pengalaman konsisten di berbagai perangkat.',
              'Modern web and mobile apps communicate with backend services over stateless HTTP/HTTPS using structured payloads to deliver consistent cross-device experiences.',
            ),
            (
              'Bab 2: Layout Responsif & Navigasi UI',
              'Chapter 2: Responsive UI Layout & Navigation',
              'Penyusunan tata letak adaptif berbasis widget/komponen, breakpoint layar, dan sistem routing.',
              'Adaptive widget/component layouts, screen breakpoints, and declarative routing systems.',
              'Desain responsif memanfaatkan LayoutBuilder, Flexbox/Grid, dan komponen adaptif agar antarmuka menyesuaikan ukuran layar ponsel, tablet, maupun desktop tanpa overflow.',
              'Responsive design leverages LayoutBuilder, Flexbox/Grid, and adaptive components so interfaces adjust seamlessly across mobile, tablet, and desktop viewports.',
            ),
            (
              'Bab 3: State Management & Event Handling',
              'Chapter 3: State Management & Event Handling',
              'Pengelolaan siklus hidup widget, interaksi pengguna, serta state lokal dan global reaktif.',
              'Widget lifecycle management, user event handling, and reactive local/global state.',
              'State management memisahkan logika bisnis dari tampilan UI sehingga setiap perubahan data otomatis memperbarui komponen antarmuka yang berlangganan secara efisien.',
              'State management decouples business logic from UI presentation so data mutations automatically rebuild subscribed interface components efficiently.',
            ),
            (
              'Bab 4: Integrasi REST API & Parsing JSON',
              'Chapter 4: RESTful API Integration & JSON Parsing',
              'Permintaan asinkron GET, POST, PUT, DELETE, serialisasi JSON, dan penanganan error jaringan.',
              'Asynchronous GET, POST, PUT, DELETE requests, JSON serialization, and network error handling.',
              'Integrasi REST API menggunakan pemrograman asinkron (Future/async-await) untuk mengirim dan mengurai payload JSON menjadi objek model Dart yang aman dari null.',
              'REST API integration uses asynchronous programming (Future/async-await) to exchange and parse JSON payloads into null-safe Dart model objects.',
            ),
            (
              'Bab 5: Autentikasi & Sinkronisasi Cloud',
              'Chapter 5: Authentication & Cloud Database Sync',
              'Manajemen sesi berbasis token, kontrol akses berbasis role, dan sinkronisasi data real-time.',
              'Token-based session management, role-based access control, and real-time cloud data sync.',
              'Lapisan keamanan aplikasi memverifikasi identitas pengguna saat login, menerapkan otorisasi per role (Admin, Dosen, Mahasiswa), dan menyinkronkan perubahan data secara real-time.',
              'Application security verifies user identity at login, enforces role-based authorization (Admin, Lecturer, Student), and synchronizes data changes in real time.',
            ),
          ],
          'PTI-102': [
            (
              'Bab 1: Berpikir Komputasional & Algoritma',
              'Chapter 1: Computational Thinking & Algorithms',
              'Dekomposisi masalah, pengenalan pola, abstraksi, pseudocode, dan simbol flowchart.',
              'Problem decomposition, pattern recognition, abstraction, pseudocode, and flowchart symbols.',
              'Algoritma adalah urutan langkah logis dan terbatas untuk menyelesaikan masalah komputasional secara deterministik, yang dapat direpresentasikan lewat pseudocode maupun diagram alir (flowchart).',
              'An algorithm is a finite sequence of logical steps to solve computational problems deterministically, represented through pseudocode or flowcharts.',
            ),
            (
              'Bab 2: Variabel, Tipe Data & Operator',
              'Chapter 2: Variables, Data Types & Operators',
              'Alokasi memori variabel, tipe data primitif (int, double, String, bool), dan operator logika.',
              'Variable memory allocation, primitive types (int, double, String, bool), and logical operators.',
              'Pemilihan tipe data yang tepat mengoptimalkan penggunaan memori dan mencegah kesalahan komputasi saat mengevaluasi ekspresi aritmatika, relasional, maupun logika boolean.',
              'Choosing appropriate data types optimizes memory usage and prevents computation errors when evaluating arithmetic, relational, and boolean expressions.',
            ),
            (
              'Bab 3: Struktur Kontrol Percabangan',
              'Chapter 3: Conditional Control Structures',
              'Pengambilan keputusan terstruktur menggunakan if, else if, else, dan switch-case.',
              'Structured decision-making using if, else if, else, and switch-case statements.',
              'Struktur percabangan mengevaluasi kondisi ekspresi boolean untuk menentukan cabang eksekusi instruksi yang sesuai dengan aturan logika program.',
              'Conditional structures evaluate boolean expressions to branch program execution according to business rules.',
            ),
            (
              'Bab 4: Perulangan & Iterasi',
              'Chapter 4: Looping & Iteration',
              'Otomatisasi eksekusi berulang memakai for, while, do-while, serta kontrol break dan continue.',
              'Automating repetitive execution using for, while, do-while, and break/continue controls.',
              'Perulangan mengeksekusi blok kode secara berulang selama kondisi terminasi terpenuhi; loop for ideal untuk jumlah iterasi pasti, sedangkan while cocok untuk kondisi dinamis.',
              'Loops repeatedly execute code blocks while a termination condition holds; for loops suit known iteration counts while while loops handle dynamic conditions.',
            ),
            (
              'Bab 5: Fungsi & Struktur Data Array',
              'Chapter 5: Functions & Array Data Structures',
              'Modularisasi kode dengan parameter dan nilai balik fungsi serta pengelolaan koleksi data array.',
              'Code modularization with parameterized functions and managing indexed array collections.',
              'Fungsi memecah program besar menjadi sub-program yang dapat digunakan ulang, sementara array menyimpan sekumpulan elemen bertipe homogen yang diakses cepat melalui indeks.',
              'Functions decompose large programs into reusable subprograms, while arrays store homogeneous element collections accessed rapidly by index.',
            ),
          ],
          'PTI-210': [
            (
              'Bab 1: Fundamental UI/UX & Design Thinking',
              'Chapter 1: Fundamentals of UI/UX & Design Thinking',
              'Perbedaan UI vs UX dan lima fase Design Thinking (Empathize, Define, Ideate, Prototype, Test).',
              'UI vs UX distinctions and the five Design Thinking phases (Empathize, Define, Ideate, Prototype, Test).',
              'User Experience (UX) berfokus pada efektivitas, efisiensi, dan kepuasan perjalanan pengguna, sedangkan User Interface (UI) merancang elemen visual dan interaktif yang memfasilitasi perjalanan tersebut.',
              'User Experience (UX) focuses on user journey effectiveness and satisfaction, while User Interface (UI) crafts the visual and interactive controls supporting that journey.',
            ),
            (
              'Bab 2: Riset Pengguna & Arsitektur Informasi',
              'Chapter 2: User Research & Information Architecture',
              'Wawancara pengguna, penyusunan user persona, user journey map, dan struktur navigasi.',
              'User interviews, user personas, user journey mapping, and information architecture.',
              'Riset pengguna menggali kebutuhan nyata audiens untuk dirangkum ke dalam persona, lalu disusun menjadi arsitektur informasi (sitemap dan alur tugas) yang intuitif.',
              'User research uncovers real audience needs synthesized into personas and organized into intuitive information architecture and task flows.',
            ),
            (
              'Bab 3: Wireframing & Prinsip Tata Letak',
              'Chapter 3: Wireframing & Layout Principles',
              'Sketsa kerangka low-fidelity, hierarki visual, grid system, whitespace, dan keterbacaan.',
              'Low-fidelity wireframes, visual hierarchy, grid systems, whitespace, and scannability.',
              'Wireframe memetakan struktur tata letak dan prioritas informasi sejak dini tanpa gangguan warna atau dekorasi sehingga tim dapat memvalidasi alur navigasi dengan cepat.',
              'Wireframes establish layout structure and information priority early without visual distractions, enabling rapid navigation validation.',
            ),
            (
              'Bab 4: Design System & Prototyping Interaktif',
              'Chapter 4: Design Systems & Interactive Prototyping',
              'Palet warna aksesibel, skala tipografi, komponen konsisten, dan prototipe high-fidelity.',
              'Accessible color palettes, typographic scales, reusable components, and high-fidelity prototypes.',
              'Design system menyatukan token warna, tipografi, dan komponen UI yang dapat digunakan ulang untuk menghasilkan prototipe interaktif high-fidelity yang siap diuji.',
              'A design system unifies color tokens, typography, and reusable UI components to build testable high-fidelity interactive prototypes.',
            ),
            (
              'Bab 5: Usability Testing & Evaluasi Heuristik',
              'Chapter 5: Usability Testing & Heuristic Evaluation',
              'Pengujian skenario tugas dengan pengguna dan evaluasi 10 Usability Heuristics Jakob Nielsen.',
              'Task-scenario user testing and evaluation using Jakob Nielsen’s 10 Usability Heuristics.',
              'Usability testing mengukur tingkat keberhasilan tugas dan titik hambatan pengguna secara langsung, dilengkapi evaluasi heuristik untuk menemukan masalah kegunaan sebelum rilis.',
              'Usability testing measures task completion and user friction directly, paired with heuristic evaluation to catch usability flaws before release.',
            ),
          ],
          'PTI-305': [
            (
              'Bab 1: SDLC & Pengantar UML',
              'Chapter 1: SDLC & Introduction to UML',
              'Siklus hidup pengembangan perangkat lunak (Waterfall, Agile) dan peran pemodelan UML.',
              'Software Development Life Cycle (Waterfall, Agile) and the role of UML modeling.',
              'Unified Modeling Language (UML) menyediakan notasi visual standar untuk memodelkan kebutuhan, struktur statis, maupun perilaku dinamis sistem perangkat lunak lintas tim.',
              'Unified Modeling Language (UML) provides standardized visual notation to model requirements, static structure, and dynamic behavior across software teams.',
            ),
            (
              'Bab 2: Analisis Kebutuhan & Use Case Diagram',
              'Chapter 2: Requirements Analysis & Use Case Diagram',
              'Spesifikasi kebutuhan fungsional/non-fungsional, aktor, use case, serta relasi include dan extend.',
              'Functional/non-functional specifications, actors, use cases, and include/extend relationships.',
              'Use Case Diagram memetakan interaksi antara aktor eksternal dengan fitur utama sistem serta memperjelas batas lingkup sistem (system boundary) dan ketergantungan antarkasus penggunaan.',
              'Use Case Diagrams map interactions between external actors and core system features while defining system boundaries and include/extend dependencies.',
            ),
            (
              'Bab 3: Pemodelan Perilaku: Activity & Sequence Diagram',
              'Chapter 3: Behavioral Modeling: Activity & Sequence Diagram',
              'Alur proses bisnis dengan swimlane (Activity) dan urutan pesan berwaktu antarobjek (Sequence).',
              'Business workflow swimlanes (Activity) and time-ordered object message exchanges (Sequence).',
              'Activity Diagram menggambarkan alur kerja paralel maupun percabangan keputusan bisnis, sedangkan Sequence Diagram merinci urutan pemanggilan pesan antarobjek secara kronologis.',
              'Activity Diagrams depict business workflows and decision branches, while Sequence Diagrams detail chronological message calls between objects.',
            ),
            (
              'Bab 4: Pemodelan Struktur: Class & Object Diagram',
              'Chapter 4: Structural Modeling: Class & Object Diagram',
              'Perancangan kelas, atribut, operasi, serta relasi asosiasi, agregasi, komposisi, dan generalisasi.',
              'Designing classes, attributes, operations, and association, aggregation, composition, and generalization.',
              'Class Diagram mendefinisikan struktur statis sistem beserta kardinalitas dan jenis relasi antarkelas yang menjadi cetak biru langsung bagi implementasi kode berorientasi objek.',
              'Class Diagrams define static system structure, multiplicity, and inter-class relationships serving as a direct blueprint for object-oriented code.',
            ),
            (
              'Bab 5: State Machine & Deployment Diagram',
              'Chapter 5: State Machine & Deployment Modeling',
              'Transisi status objek berbasis event (State Machine) dan topologi node infrastruktur (Deployment).',
              'Event-driven object state transitions (State Machine) and infrastructure node topology (Deployment).',
              'State Machine Diagram memodelkan siklus perubahan status objek akibat pemicu event, sedangkan Deployment Diagram memetakan penempatan artefak perangkat lunak pada node server dan klien.',
              'State Machine Diagrams model event-triggered object state lifecycles, while Deployment Diagrams map software artifacts onto client and server nodes.',
            ),
          ],
        };

    final result = <CourseChapter>[];
    specs.forEach((courseCode, chapterList) {
      for (var idx = 0; idx < chapterList.length; idx++) {
        final chNum = idx + 1;
        final item = chapterList[idx];
        final chId = '${courseCode.toLowerCase()}_ch_$chNum';
        result.add(
          CourseChapter(
            id: chId,
            courseCode: courseCode,
            chapterNumber: chNum,
            titleId: item.$1,
            titleEn: item.$2,
            topics: [
              LessonTopic(
                id: '${chId}_t1',
                titleId: '${item.$1} — Konsep Inti',
                titleEn: '${item.$2} — Core Concepts',
                summaryId: item.$3,
                summaryEn: item.$4,
                contentId: item.$5,
                contentEn: item.$6,
                isCompleted:
                    (courseCode == 'PTI-201' && chNum <= 2) ||
                    (courseCode == 'PTI-204' && chNum == 1) ||
                    (courseCode == 'PTI-102' && chNum <= 2),
              ),
              LessonTopic(
                id: '${chId}_t2',
                titleId: '${item.$1} — Studi Kasus & Implementasi',
                titleEn: '${item.$2} — Case Study & Implementation',
                summaryId:
                    'Penerapan praktis ${item.$1} pada studi kasus pengembangan sistem informasi.',
                summaryEn:
                    'Practical application of ${item.$2} in an information system case study.',
                contentId:
                    'Pada bagian implementasi ${item.$1}, mahasiswa menerapkan prinsip inti ke dalam rancangan nyata, memverifikasi hasil keluaran, serta mengevaluasi kesiapan sebelum mengerjakan Posttest 25 soal.',
                contentEn:
                    'In this implementation section of ${item.$2}, students apply core principles to a realistic design, verify outputs, and review readiness before taking the 25-question Posttest.',
                isCompleted:
                    (courseCode == 'PTI-201' && chNum <= 2) ||
                    (courseCode == 'PTI-102' && chNum <= 2),
              ),
            ],
          ),
        );
      }
    });
    return result;
  }

  static List<QuizQuestion> generateChapterQuestions({
    required String courseCode,
    required String courseNameId,
    required String courseNameEn,
    required CourseChapter chapter,
    required bool isPosttest,
  }) {
    final prefix = isPosttest ? 'post' : 'pre';
    final topicA = chapter.topics.isNotEmpty ? chapter.topics.first : null;
    final topicB = chapter.topics.length > 1 ? chapter.topics[1] : topicA;

    final stemsId = <String>[
      'Tujuan utama mempelajari ${chapter.titleId} pada mata kuliah $courseNameId adalah...',
      'Manakah pernyataan yang paling akurat menggambarkan konsep inti ${chapter.titleId}?',
      'Dalam penerapan ${chapter.titleId}, langkah pertama yang harus dilakukan pengembang adalah...',
      'Kesalahan umum yang sering terjadi ketika mengabaikan prinsip ${chapter.titleId} adalah...',
      'Bagaimana keterkaitan ${chapter.titleId} dengan kualitas arsitektur $courseNameId?',
      'Pada studi kasus ${topicA?.titleId ?? chapter.titleId}, indikator keberhasilan rancangan ditunjukkan oleh...',
      'Mengapa standar dan aturan pada ${chapter.titleId} wajib diterapkan secara konsisten dalam tim?',
      'Ketika terjadi ketidaksesuaian hasil pada implementasi ${chapter.titleId}, tindakan evaluasi terbaik adalah...',
      'Manakah pendekatan yang paling sesuai untuk mengoptimalkan performa pada topik ${chapter.titleId}?',
      'Peran utama dokumentasi dan struktur pada ${chapter.titleId} dalam siklus pengembangan sistem adalah...',
      'Jika kebutuhan pengguna berubah pada tahap ${chapter.titleId}, strategi adaptasi yang tepat adalah...',
      'Ciri utama solusi yang telah memenuhi kaidah ${chapter.titleId} dengan baik adalah...',
      'Dalam konteks $courseNameId, perbedaan mendasar antara pendekatan terstruktur dan ad-hoc pada ${chapter.titleId} terletak pada...',
      'Aspek validasi yang wajib diperiksa sebelum beralih dari ${chapter.titleId} ke bab berikutnya adalah...',
      'Pada skenario kolaborasi tim proyek $courseNameId, manfaat langsung penerapan ${chapter.titleId} adalah...',
      'Bagaimana cara mencegah redundansi dan inkonsistensi saat menerapkan ${chapter.titleId}?',
      'Ketika melakukan pengujian fungsional terkait ${chapter.titleId}, fokus utama pengujian adalah...',
      'Komponen kunci yang menjadi fondasi utama dalam ${chapter.titleId} adalah...',
      'Dampak jangka panjang terhadap pemeliharaan sistem apabila ${chapter.titleId} dirancang secara modular adalah...',
      'Pada tahap analisis masalah di ${chapter.titleId}, informasi terpenting yang harus diidentifikasi terlebih dahulu adalah...',
      'Manakah praktik terbaik (best practice) yang direkomendasikan pada ${topicB?.titleId ?? chapter.titleId}?',
      'Saat membandingkan dua alternatif rancangan pada ${chapter.titleId}, kriteria pemilihan utama adalah...',
      'Mengapa pengujian kasus batas (edge case) penting dalam implementasi ${chapter.titleId}?',
      'Dalam evaluasi akhir ${chapter.titleId}, bukti bahwa mahasiswa telah menguasai kompetensi bab ini adalah...',
      'Kesimpulan paling tepat mengenai posisi ${chapter.titleId} dalam keseluruhan kurikulum $courseNameId adalah...',
    ];

    final stemsEn = <String>[
      'The primary objective of studying ${chapter.titleEn} in $courseNameEn is...',
      'Which statement most accurately describes the core concept of ${chapter.titleEn}?',
      'When applying ${chapter.titleEn}, the first step a developer should take is...',
      'A common pitfall when neglecting the principles of ${chapter.titleEn} is...',
      'How does ${chapter.titleEn} contribute to overall architecture quality in $courseNameEn?',
      'In the case study of ${topicA?.titleEn ?? chapter.titleEn}, design success is demonstrated by...',
      'Why must standards in ${chapter.titleEn} be applied consistently across a development team?',
      'When an implementation discrepancy occurs in ${chapter.titleEn}, the best corrective action is...',
      'Which approach best optimizes performance and reliability in ${chapter.titleEn}?',
      'The primary role of structure and documentation in ${chapter.titleEn} is...',
      'If user requirements evolve during ${chapter.titleEn}, the appropriate adaptation strategy is...',
      'A key characteristic of a solution that properly satisfies ${chapter.titleEn} is...',
      'Within $courseNameEn, the fundamental difference between structured and ad-hoc work in ${chapter.titleEn} lies in...',
      'Which validation aspect must be verified before advancing from ${chapter.titleEn} to the next chapter?',
      'In a collaborative $courseNameEn project, the immediate benefit of applying ${chapter.titleEn} is...',
      'How can redundancy and inconsistency be prevented when implementing ${chapter.titleEn}?',
      'When conducting functional verification for ${chapter.titleEn}, the primary testing focus is...',
      'The foundational building block emphasized throughout ${chapter.titleEn} is...',
      'The long-term maintenance impact of designing ${chapter.titleEn} modularly is...',
      'During problem analysis in ${chapter.titleEn}, the most critical information to identify first is...',
      'Which best practice is recommended in ${topicB?.titleEn ?? chapter.titleEn}?',
      'When comparing two design alternatives in ${chapter.titleEn}, the primary selection criterion is...',
      'Why is edge-case verification important when implementing ${chapter.titleEn}?',
      'In the final assessment of ${chapter.titleEn}, mastery of this chapter is demonstrated by...',
      'The most accurate conclusion regarding ${chapter.titleEn} within $courseNameEn is...',
    ];

    final questions = <QuizQuestion>[];
    for (var i = 0; i < 25; i++) {
      final correctPos = (i + chapter.chapterNumber + (isPosttest ? 2 : 1)) % 4;
      final coreSummaryId = topicA?.summaryId ?? chapter.titleId;
      final coreSummaryEn = topicA?.summaryEn ?? chapter.titleEn;

      final correctOptId =
          'Menerapkan prinsip ${chapter.titleId} secara sistematis ($coreSummaryId) untuk menjaga konsistensi, validitas, dan kemudahan pemeliharaan sistem.';
      final correctOptEn =
          'Applying ${chapter.titleEn} principles systematically ($coreSummaryEn) to maintain system consistency, validity, and maintainability.';

      final distractorsId = <String>[
        'Mengabaikan struktur perancangan awal dan langsung menulis kode tanpa validasi spesifikasi kebutuhan.',
        'Menyatukan seluruh logika dan data dalam satu blok tunggal tanpa pemisahan tanggung jawab komponen.',
        'Melewati tahap pengujian dan verifikasi keluaran karena dianggap tidak memengaruhi keandalan sistem.',
      ];

      final distractorsEn = <String>[
        'Skipping initial structural design and writing ad-hoc code without validating requirements.',
        'Coupling all logic and data into a single monolithic block without separation of concerns.',
        'Bypassing output verification and testing under the assumption that reliability is unaffected.',
      ];

      final optsId = <String>[];
      final optsEn = <String>[];
      var dIdx = 0;
      for (var optSlot = 0; optSlot < 4; optSlot++) {
        if (optSlot == correctPos) {
          optsId.add(correctOptId);
          optsEn.add(correctOptEn);
        } else {
          optsId.add(distractorsId[dIdx]);
          optsEn.add(distractorsEn[dIdx]);
          dIdx++;
        }
      }

      final optionLetters = ['A', 'B', 'C', 'D'];
      final correctLetter = optionLetters[correctPos];

      questions.add(
        QuizQuestion(
          id: '${prefix}_${chapter.id}_q_${i + 1}',
          questionId: '${i + 1}. ${stemsId[i]}',
          questionEn: '${i + 1}. ${stemsEn[i]}',
          optionsId: optsId,
          optionsEn: optsEn,
          correctIndex: correctPos,
          explanationId:
              'Jawaban benar adalah $correctLetter. Pada ${chapter.titleId}, fokus utamanya adalah $coreSummaryId sehingga sistem tetap terstruktur, valid, dan mudah dikembangkan. Opsi lainnya mengabaikan kaidah perancangan dan pengujian.',
          explanationEn:
              'The correct answer is $correctLetter. In ${chapter.titleEn}, the core focus is $coreSummaryEn so the system remains structured, valid, and maintainable. The other options violate design and verification best practices.',
        ),
      );
    }
    return questions;
  }

  static List<DiscussionPost> discussions() {
    return [
      const DiscussionPost(
        id: 'disc_init_1',
        authorName: 'Dosen Pengampu',
        authorRoleLabel: 'Dosen',
        title: 'Urutan Belajar Bab 1 ke Bab 5 & Pengerjaan Pretest/Posttest',
        message: 'Seluruh 5 bab materi pada 6 mata kuliah sudah tersedia. Kerjakan Pretest (25 soal) sebelum membaca materi, lalu selesaikan Posttest (25 soal) setelah memahami tiap bab.',
        createdAtLabel: 'Hari ini, 08:00',
        replies: [
          DiscussionReply(
            id: 'rep_init_1',
            authorName: 'Alimiana Rizka Pratama',
            authorRoleLabel: 'Mahasiswa',
            message: 'Siap Pak/Bu, seluruh materi bab dan evaluasi sudah tampil lengkap per mata kuliah.',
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
        titleId: 'Presensi QR - Pertemuan 15 (+10 XP)',
        titleEn: 'QR Attendance - Session 15 (+10 XP)',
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
    ];
  }
}
