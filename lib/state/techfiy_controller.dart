import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/activity_log.dart';
import '../models/course_module.dart';
import '../models/discussion_item.dart';
import '../models/techfiy_course_meta.dart';
import '../models/user_profile.dart';

typedef JsonMap = Map<String, dynamic>;
typedef FirestoreQuerySnapshot = QuerySnapshot<JsonMap>;

class TechfiyController extends ChangeNotifier {
  void updateUserName(String name) {
    final clean = name.trim();
    if (currentUser == null || clean.isEmpty) return;
    currentUser = currentUser!.copyWith(name: clean);
    notifyListeners();
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isEnglish = false;
  ThemeMode themeMode = ThemeMode.light;
  bool showSplash = true;
  bool isAuthLoading = false;
  UserProfile? currentUser;

  final List<CourseChapter> chapters = [];
  final List<DiscussionPost> discussions = [];
  final List<ActivityLog> activities = [];
  final Map<String, QuizAttemptResult> quizResults = {};

  Timer? _splashTimer;
  StreamSubscription<User?>? _authSub;

  TechfiyController() {
    setChapters(InitialTechfiyData.chapters());
    setDiscussions(InitialTechfiyData.discussions());
    setActivities(InitialTechfiyData.activities());
    startSplash();
    _listenAuthChanges();
  }

  Future<JsonMap?> _findPreRegisteredUser(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) return null;

    final byEmailDoc = await _firestore
        .collection('users')
        .doc(cleanEmail)
        .get();
    if (byEmailDoc.exists && byEmailDoc.data() != null) {
      return byEmailDoc.data();
    }

    final query = await _firestore
        .collection('users')
        .where('email', isEqualTo: cleanEmail)
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      return query.docs.first.data();
    }
    return null;
  }

  void _listenAuthChanges() {
    _authSub = _auth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser == null) {
        if (currentUser != null && !currentUser!.id.startsWith('user_')) {
          currentUser = null;
          quizResults.clear();
          notifyListeners();
        }
        return;
      }

      if (currentUser?.id == firebaseUser.uid) return;

      try {
        final doc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();
        if (doc.exists && doc.data() != null) {
          currentUser = UserProfile.fromMap(doc.data()!);
          notifyListeners();
          await _loadUserQuizResultsFromFirestore(firebaseUser.uid);
        } else if (firebaseUser.email != null) {
          final preReg = await _findPreRegisteredUser(firebaseUser.email!);
          if (preReg != null) {
            currentUser = UserProfile.fromMap({
              ...preReg,
              'id': firebaseUser.uid,
              'email': firebaseUser.email,
            });
            notifyListeners();
            await _loadUserQuizResultsFromFirestore(firebaseUser.uid);
          }
        }
      } catch (_) {
        // Abaikan jika offline sementara; proses login akan mengisi currentUser
      }
    });
  }

  void startSplash({Duration duration = const Duration(milliseconds: 1400)}) {
    _splashTimer?.cancel();
    showSplash = true;
    notifyListeners();
    _splashTimer = Timer(duration, () {
      showSplash = false;
      notifyListeners();
    });
  }

  void skipSplash() {
    _splashTimer?.cancel();
    if (showSplash) {
      showSplash = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _authSub?.cancel();
    super.dispose();
  }

  String t(String idText, String enText) => isEnglish ? enText : idText;

  void toggleLanguage() {
    isEnglish = !isEnglish;
    notifyListeners();
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // ===========================================================================
  // FIREBASE AUTHENTICATION & FIRESTORE USER SYNC
  // ===========================================================================

  Future<String?> signUpWithEmail({
    required String name,
    required String email,
    required String identityNumber,
    required String password,
    required AppRole role,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanIdentity = identityNumber.trim();

    isAuthLoading = true;
    notifyListeners();

    try {
      if (role == AppRole.mahasiswa) {
        final anyWhitelist = await _firestore
            .collection('allowed_nim')
            .limit(1)
            .get();
        if (anyWhitelist.docs.isNotEmpty) {
          final nimDoc = await _firestore
              .collection('allowed_nim')
              .doc(cleanIdentity)
              .get();
          if (!nimDoc.exists) {
            return t(
              'NIM $cleanIdentity belum terdaftar oleh Admin. Hubungi Admin untuk mendaftarkan NIM Anda.',
              'NIM $cleanIdentity is not registered by Admin yet. Please contact Admin.',
            );
          }
          final data = nimDoc.data();
          if (data != null && data['isClaimed'] == true) {
            return t(
              'NIM $cleanIdentity sudah digunakan oleh akun lain.',
              'NIM $cleanIdentity has already been claimed by another account.',
            );
          }
        }
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final uid = credential.user!.uid;
      await credential.user!.updateDisplayName(cleanName);

      final preReg = await _findPreRegisteredUser(cleanEmail);
      AppRole resolvedRole = role;
      if (preReg != null && preReg['role'] != null) {
        resolvedRole = AppRole.values.firstWhere(
          (r) => r.name == preReg['role'].toString(),
          orElse: () => role,
        );
      }

      final profile = UserProfile(
        id: uid,
        name: cleanName,
        email: cleanEmail,
        identityNumber: cleanIdentity,
        role: resolvedRole,
        xp: 50,
      );

      await _firestore.collection('users').doc(uid).set({
        ...profile.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (preReg != null) {
        await _firestore
            .collection('users')
            .doc(cleanEmail)
            .delete()
            .catchError((_) {});
      }

      if (resolvedRole == AppRole.mahasiswa && cleanIdentity.isNotEmpty) {
        final nimRef = _firestore.collection('allowed_nim').doc(cleanIdentity);
        final nimSnap = await nimRef.get();
        if (nimSnap.exists) {
          await nimRef.update({
            'isClaimed': true,
            'claimedByUid': uid,
            'claimedEmail': cleanEmail,
            'claimedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      currentUser = profile;
      quizResults.clear();
      _recordActivity(
        type: ActivityType.profileUpdated,
        titleId:
            'Mendaftar akun ${profile.roleLabel(isEnglish: false)} ($cleanName)',
        titleEn:
            'Registered ${profile.roleLabel(isEnglish: true)} account ($cleanName)',
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthError(e);
    } catch (e) {
      return t(
        'Terjadi kesalahan saat mendaftar: $e',
        'An error occurred during sign up: $e',
      );
    } finally {
      isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<String?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    isAuthLoading = true;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final uid = credential.user!.uid;
      final userRef = _firestore.collection('users').doc(uid);
      final doc = await userRef.get();

      if (doc.exists && doc.data() != null) {
        currentUser = UserProfile.fromMap(doc.data()!);
      } else {
        final preReg = await _findPreRegisteredUser(cleanEmail);
        final fallbackName =
            preReg?['name']?.toString().trim().isNotEmpty == true
            ? preReg!['name'].toString().trim()
            : (credential.user?.displayName?.trim().isNotEmpty == true
                  ? credential.user!.displayName!.trim()
                  : cleanEmail.split('@').first);

        final resolvedRole = preReg != null && preReg['role'] != null
            ? AppRole.values.firstWhere(
                (r) => r.name == preReg['role'].toString(),
                orElse: () => AppRole.mahasiswa,
              )
            : AppRole.mahasiswa;

        final profile = UserProfile(
          id: uid,
          name: fallbackName,
          email: cleanEmail,
          role: resolvedRole,
          xp: 120,
        );
        await userRef.set({
          ...profile.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (preReg != null) {
          await _firestore
              .collection('users')
              .doc(cleanEmail)
              .delete()
              .catchError((_) {});
        }
        currentUser = profile;
      }

      await _loadUserQuizResultsFromFirestore(uid);

      _recordActivity(
        type: ActivityType.profileUpdated,
        titleId:
            'Masuk sebagai ${currentUser!.roleLabel(isEnglish: false)} (${currentUser!.name})',
        titleEn:
            'Logged in as ${currentUser!.roleLabel(isEnglish: true)} (${currentUser!.name})',
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthError(e);
    } catch (e) {
      return t('Gagal masuk ke akun: $e', 'Failed to sign in: $e');
    } finally {
      isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<String?> signInWithGoogle({
    AppRole defaultRole = AppRole.mahasiswa,
  }) async {
    isAuthLoading = true;
    notifyListeners();

    try {
      final provider = GoogleAuthProvider();
      final credential = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        return t('Login Google dibatalkan.', 'Google sign-in was cancelled.');
      }

      final uid = firebaseUser.uid;
      final cleanEmail = (firebaseUser.email ?? '').trim().toLowerCase();
      final userRef = _firestore.collection('users').doc(uid);
      final doc = await userRef.get();

      if (doc.exists && doc.data() != null) {
        currentUser = UserProfile.fromMap(doc.data()!);
      } else {
        final preReg = await _findPreRegisteredUser(cleanEmail);
        final displayName =
            preReg?['name']?.toString().trim().isNotEmpty == true
            ? preReg!['name'].toString().trim()
            : (firebaseUser.displayName?.trim().isNotEmpty == true
                  ? firebaseUser.displayName!.trim()
                  : (cleanEmail.split('@').first.isNotEmpty
                        ? cleanEmail.split('@').first
                        : 'Pengguna Google'));

        final resolvedRole = preReg != null && preReg['role'] != null
            ? AppRole.values.firstWhere(
                (r) => r.name == preReg['role'].toString(),
                orElse: () => defaultRole,
              )
            : defaultRole;

        final profile = UserProfile(
          id: uid,
          name: displayName,
          email: cleanEmail,
          role: resolvedRole,
          xp: 120,
        );

        await userRef.set({
          ...profile.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (preReg != null && cleanEmail.isNotEmpty) {
          await _firestore
              .collection('users')
              .doc(cleanEmail)
              .delete()
              .catchError((_) {});
        }
        currentUser = profile;
      }

      await _loadUserQuizResultsFromFirestore(uid);

      _recordActivity(
        type: ActivityType.profileUpdated,
        titleId:
            'Masuk via Google sebagai ${currentUser!.roleLabel(isEnglish: false)} (${currentUser!.name})',
        titleEn:
            'Signed in via Google as ${currentUser!.roleLabel(isEnglish: true)} (${currentUser!.name})',
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthError(e);
    } catch (e) {
      return t('Login Google gagal: $e', 'Google sign-in failed: $e');
    } finally {
      isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthError(e);
    } catch (e) {
      return t(
        'Gagal mengirim email reset kata sandi: $e',
        'Failed to send password reset email: $e',
      );
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
      case 'wrong-password':
        return t(
          'Email atau kata sandi salah. Periksa kembali atau klik "Lupa kata sandi?".',
          'Incorrect email or password. Please try again or click "Forgot password?".',
        );
      case 'email-already-in-use':
        return t(
          'Email ini sudah terdaftar. Silakan pindah ke tab Masuk.',
          'This email is already registered. Please switch to the Sign In tab.',
        );
      case 'weak-password':
        return t(
          'Kata sandi terlalu lemah (minimal 6 karakter).',
          'Password is too weak (minimum 6 characters).',
        );
      case 'invalid-email':
        return t('Format email tidak valid.', 'Invalid email format.');
      case 'network-request-failed':
        return t(
          'Koneksi internet terputus. Periksa jaringan Anda.',
          'Network connection failed. Please check your internet.',
        );
      default:
        return e.message ?? t('Autentikasi gagal.', 'Authentication failed.');
    }
  }

  void login({
    required AppRole role,
    required String name,
    bool isRegister = false,
  }) {
    final cleanName = name.trim();
    const probe = UserProfile(id: 'probe', name: '', role: AppRole.mahasiswa);
    final resolvedName = cleanName.isEmpty
        ? (role == AppRole.mahasiswa && !isRegister
              ? InitialTechfiyData.defaultUser().name
              : probe.copyWith(role: role).defaultName(isEnglish: isEnglish))
        : cleanName;

    final startingXp =
        (role == AppRole.mahasiswa &&
            resolvedName == InitialTechfiyData.defaultUser().name)
        ? 275
        : (isRegister ? 50 : 120);

    currentUser = UserProfile(
      id: 'user_${role.name}_${DateTime.now().millisecondsSinceEpoch}',
      name: resolvedName,
      role: role,
      xp: startingXp,
    );

    _recordActivity(
      type: ActivityType.profileUpdated,
      titleId: isRegister
          ? 'Mendaftar akun ${currentUser!.roleLabel(isEnglish: false)} ($resolvedName)'
          : 'Masuk sebagai ${currentUser!.roleLabel(isEnglish: false)} ($resolvedName)',
      titleEn: isRegister
          ? 'Registered ${currentUser!.roleLabel(isEnglish: true)} account ($resolvedName)'
          : 'Logged in as ${currentUser!.roleLabel(isEnglish: true)} ($resolvedName)',
    );
    notifyListeners();
  }

  Future<void> logout() async {
    if (currentUser != null) {
      _recordActivity(
        type: ActivityType.profileUpdated,
        titleId: 'Keluar dari akun ${currentUser!.name}',
        titleEn: 'Logged out from ${currentUser!.name}',
      );
    }
    currentUser = null;
    quizResults.clear();
    notifyListeners();
    try {
      await _auth.signOut();
    } catch (_) {}
  }

  // ===========================================================================
  // ADMIN MANAGEMENT (NIM WHITELIST & USER ROLES)
  // ===========================================================================

  Future<String?> addAllowedNim({
    required String nim,
    String studentName = '',
    AppRole role = AppRole.mahasiswa,
  }) async {
    final cleanNim = nim.trim();
    if (cleanNim.isEmpty) {
      return t('NIM wajib diisi.', 'NIM is required.');
    }
    try {
      await _firestore.collection('allowed_nim').doc(cleanNim).set({
        'nim': cleanNim,
        'name': studentName.trim(),
        'role': role.name,
        'isClaimed': false,
        'addedBy': currentUser?.id ?? 'admin',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return null;
    } catch (e) {
      return t('Gagal menyimpan NIM: $e', 'Failed to save NIM: $e');
    }
  }

  Future<void> removeAllowedNim(String nim) async {
    await _firestore.collection('allowed_nim').doc(nim.trim()).delete();
  }

  Future<void> updateUserRole({
    required String uid,
    required AppRole newRole,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'role': newRole.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<FirestoreQuerySnapshot> streamAllowedNims() {
    return _firestore
        .collection('allowed_nim')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<FirestoreQuerySnapshot> streamAllUsers() {
    return _firestore.collection('users').snapshots();
  }

  // ===========================================================================
  // QUIZ PRETEST & POSTTEST (25 SOAL/BAB, 1X PENGERJAAN + FIRESTORE SYNC)
  // ===========================================================================

  List<CourseChapter> chaptersForCourse(String courseCode) {
    final matched = chapters.where((c) => c.courseCode == courseCode).toList();
    if (matched.isNotEmpty) return matched;
    return InitialTechfiyData.chapters()
        .where((c) => c.courseCode == courseCode)
        .toList();
  }

  String quizAttemptKey({
    required bool isPosttest,
    required String courseCode,
    required String chapterId,
  }) {
    return '${isPosttest ? 'post' : 'pre'}_${courseCode}_$chapterId';
  }

  QuizAttemptResult? getQuizResult({
    required bool isPosttest,
    required String courseCode,
    required String chapterId,
  }) {
    return quizResults[quizAttemptKey(
      isPosttest: isPosttest,
      courseCode: courseCode,
      chapterId: chapterId,
    )];
  }

  Future<void> _loadUserQuizResultsFromFirestore(String uid) async {
    if (uid.isEmpty || uid.startsWith('user_')) return;
    try {
      final snap = await _firestore
          .collection('users')
          .doc(uid)
          .collection('quiz_results')
          .get();
      quizResults.clear();
      for (final doc in snap.docs) {
        final data = doc.data();
        final courseCode = (data['courseCode'] ?? '').toString();
        final chapterId = (data['chapterId'] ?? '').toString();
        final isPosttest = data['isPosttest'] == true;
        final rawAnswers =
            data['selectedAnswers'] as List<dynamic>? ?? const [];
        final selectedAnswers = rawAnswers
            .map((e) => (e as num?)?.toInt() ?? 0)
            .toList();

        final courseMatches = TechfiyCourseMeta.defaultCourses.where(
          (c) => c.code == courseCode,
        );
        final chapterMatches = chaptersForCourse(
          courseCode,
        ).where((ch) => ch.id == chapterId);
        if (courseMatches.isEmpty || chapterMatches.isEmpty) continue;

        final course = courseMatches.first;
        final chapter = chapterMatches.first;
        final questions = InitialTechfiyData.generateChapterQuestions(
          courseCode: course.code,
          courseNameId: course.nameId,
          courseNameEn: course.nameEn,
          chapter: chapter,
          isPosttest: isPosttest,
        );

        final key = quizAttemptKey(
          isPosttest: isPosttest,
          courseCode: courseCode,
          chapterId: chapterId,
        );
        final correctCount = (data['correctCount'] as num?)?.toInt() ?? 0;
        final score = (data['score'] as num?)?.toInt() ?? 0;
        final ts = data['completedAt'];
        final completedAt = ts is Timestamp ? ts.toDate() : DateTime.now();

        quizResults[key] = QuizAttemptResult(
          attemptKey: key,
          courseCode: courseCode,
          chapterId: chapterId,
          isPosttest: isPosttest,
          questions: questions,
          selectedAnswers: selectedAnswers,
          correctCount: correctCount,
          score: score,
          completedAt: completedAt,
        );
      }
      notifyListeners();
    } catch (_) {
      // Tetap gunakan state lokal jika sedang offline
    }
  }

  void submitQuizAttempt({
    required bool isPosttest,
    required String courseCode,
    required String courseNameId,
    required String courseNameEn,
    required CourseChapter chapter,
    required List<QuizQuestion> questions,
    required List<int> selectedAnswers,
    required int xpReward,
  }) {
    final key = quizAttemptKey(
      isPosttest: isPosttest,
      courseCode: courseCode,
      chapterId: chapter.id,
    );
    if (quizResults.containsKey(key)) return;

    var correctCount = 0;
    for (var i = 0; i < questions.length; i++) {
      if (i < selectedAnswers.length &&
          selectedAnswers[i] == questions[i].correctIndex) {
        correctCount++;
      }
    }
    final score = questions.isEmpty
        ? 0
        : ((correctCount / questions.length) * 100).round();

    quizResults[key] = QuizAttemptResult(
      attemptKey: key,
      courseCode: courseCode,
      chapterId: chapter.id,
      isPosttest: isPosttest,
      questions: questions,
      selectedAnswers: List<int>.from(selectedAnswers),
      correctCount: correctCount,
      score: score,
      completedAt: DateTime.now(),
    );

    final uid = currentUser?.id;
    if (uid != null && uid.isNotEmpty && !uid.startsWith('user_')) {
      _firestore
          .collection('users')
          .doc(uid)
          .collection('quiz_results')
          .doc(key)
          .set({
            'attemptKey': key,
            'courseCode': courseCode,
            'chapterId': chapter.id,
            'chapterTitle': chapter.titleId,
            'isPosttest': isPosttest,
            'correctCount': correctCount,
            'totalQuestions': questions.length,
            'score': score,
            'selectedAnswers': selectedAnswers,
            'completedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .catchError((_) {});
    }

    final label = isPosttest ? 'Posttest' : 'Pretest';
    addXp(
      xpReward,
      titleId:
          '$label $courseNameId (${chapter.titleId}) • Nilai $score ($correctCount/${questions.length})',
      titleEn:
          '$label $courseNameEn (${chapter.titleEn}) • Score $score ($correctCount/${questions.length})',
    );
  }

  // ===========================================================================
  // XP, CHAPTERS, DISCUSSIONS & ACTIVITIES
  // ===========================================================================

  void addXp(int amount, {required String titleId, required String titleEn}) {
    if (currentUser != null) {
      final nextXp = (currentUser!.xp + amount) < 0
          ? 0
          : currentUser!.xp + amount;
      currentUser = currentUser!.copyWith(xp: nextXp);
      _syncUserXpToFirestore(nextXp);
    }
    _recordActivity(
      type: ActivityType.lessonCompleted,
      titleId: amount > 0 ? '$titleId (+$amount XP)' : titleId,
      titleEn: amount > 0 ? '$titleEn (+$amount XP)' : titleEn,
    );
    notifyListeners();
  }

  void _syncUserXpToFirestore(int nextXp) {
    final uid = currentUser?.id;
    if (uid == null || uid.startsWith('user_')) return;
    _firestore
        .collection('users')
        .doc(uid)
        .update({'xp': nextXp, 'updatedAt': FieldValue.serverTimestamp()})
        .catchError((_) {});
  }

  void setChapters(List<CourseChapter> newChapters) {
    chapters
      ..clear()
      ..addAll(newChapters);
    notifyListeners();
  }

  void setDiscussions(List<DiscussionPost> newPosts) {
    discussions
      ..clear()
      ..addAll(newPosts);
    notifyListeners();
  }

  void setActivities(List<ActivityLog> newLogs) {
    activities
      ..clear()
      ..addAll(newLogs);
    notifyListeners();
  }

  void addChapter({
    required String titleId,
    required String titleEn,
    List<LessonTopic>? initialTopics,
  }) {
    final nextNumber = chapters.length + 1;
    final cleanId = titleId.trim().isEmpty
        ? 'Bab $nextNumber Konsep Lanjutan'
        : titleId.trim();
    final cleanEn = titleEn.trim().isEmpty
        ? 'Chapter $nextNumber Advanced Concept'
        : titleEn.trim();

    final topics = (initialTopics != null && initialTopics.isNotEmpty)
        ? initialTopics
        : [
            LessonTopic(
              id: 'topic_${nextNumber}_1',
              titleId: 'Bab $nextNumber - Pengantar Konsep Lanjutan',
              titleEn: 'Chapter $nextNumber - Advanced Concept Intro',
              summaryId: 'Ringkasan konsep inti pada bab ke-$nextNumber.',
              summaryEn: 'Core concept summary for chapter $nextNumber.',
              contentId:
                  'Materi Bab $nextNumber disusun berurutan sebagai kelanjutan dari bab sebelumnya.',
              contentEn:
                  'Chapter $nextNumber material is structured sequentially as a continuation of previous chapters.',
            ),
          ];

    final chapterId =
        'chapter_${nextNumber}_${DateTime.now().millisecondsSinceEpoch}';

    chapters.add(
      CourseChapter(
        id: chapterId,
        chapterNumber: nextNumber,
        titleId: cleanId,
        titleEn: cleanEn,
        topics: topics,
      ),
    );

    _firestore
        .collection('chapters')
        .doc(chapterId)
        .set({
          'id': chapterId,
          'chapterNumber': nextNumber,
          'titleId': cleanId,
          'titleEn': cleanEn,
          'createdBy': currentUser?.id ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        })
        .catchError((_) {});

    _recordActivity(
      type: ActivityType.chapterAdded,
      titleId: 'Menambahkan Bab $nextNumber: $cleanId',
      titleEn: 'Added Chapter $nextNumber: $cleanEn',
    );
    notifyListeners();
  }

  void toggleTopicCompleted({
    required String chapterId,
    required String topicId,
    int xpReward = 25,
  }) {
    final chapterIndex = chapters.indexWhere((c) => c.id == chapterId);
    if (chapterIndex == -1) return;

    final chapter = chapters[chapterIndex];
    final topicIndex = chapter.topics.indexWhere((t) => t.id == topicId);
    if (topicIndex == -1) return;

    final targetTopic = chapter.topics[topicIndex];
    final nextCompleted = !targetTopic.isCompleted;

    final updatedTopics = List<LessonTopic>.from(chapter.topics);
    updatedTopics[topicIndex] = targetTopic.copyWith(
      isCompleted: nextCompleted,
    );

    chapters[chapterIndex] = chapter.copyWith(topics: updatedTopics);

    if (currentUser != null) {
      final deltaXp = nextCompleted ? xpReward : -xpReward;
      final nextXp = (currentUser!.xp + deltaXp) < 0
          ? 0
          : currentUser!.xp + deltaXp;
      currentUser = currentUser!.copyWith(xp: nextXp);
      _syncUserXpToFirestore(nextXp);
    }

    _recordActivity(
      type: ActivityType.lessonCompleted,
      titleId: nextCompleted
          ? 'Menyelesaikan topik: ${targetTopic.titleId} (+$xpReward XP)'
          : 'Membatalkan status selesai topik: ${targetTopic.titleId}',
      titleEn: nextCompleted
          ? 'Completed topic: ${targetTopic.titleEn} (+$xpReward XP)'
          : 'Unmarked completed topic: ${targetTopic.titleEn}',
    );
    notifyListeners();
  }

  void addDiscussionPost({required String title, required String message}) {
    final cleanTitle = title.trim();
    final cleanMessage = message.trim();
    if (cleanTitle.isEmpty || cleanMessage.isEmpty) return;

    final authorName =
        currentUser?.name ?? (isEnglish ? 'Guest User' : 'Pengguna Tamu');
    final authorRole = currentUser != null
        ? currentUser!.roleLabel(isEnglish: isEnglish)
        : (isEnglish ? 'Member' : 'Anggota');
    final postId = 'disc_${DateTime.now().millisecondsSinceEpoch}';

    discussions.insert(
      0,
      DiscussionPost(
        id: postId,
        authorName: authorName,
        authorRoleLabel: authorRole,
        title: cleanTitle,
        message: cleanMessage,
        createdAtLabel: _nowLabel(),
      ),
    );

    _firestore
        .collection('discussions')
        .doc(postId)
        .set({
          'id': postId,
          'authorId': currentUser?.id ?? '',
          'authorName': authorName,
          'authorRoleLabel': authorRole,
          'title': cleanTitle,
          'message': cleanMessage,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .catchError((_) {});

    _recordActivity(
      type: ActivityType.discussionPosted,
      titleId: 'Membuat topik diskusi: $cleanTitle',
      titleEn: 'Created discussion topic: $cleanTitle',
    );
    notifyListeners();
  }

  void addDiscussionReply({required String postId, required String message}) {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) return;

    final index = discussions.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final authorName =
        currentUser?.name ?? (isEnglish ? 'Guest User' : 'Pengguna Tamu');
    final authorRole = currentUser != null
        ? currentUser!.roleLabel(isEnglish: isEnglish)
        : (isEnglish ? 'Member' : 'Anggota');

    final post = discussions[index];
    final nextReplies = List<DiscussionReply>.from(post.replies)
      ..add(
        DiscussionReply(
          id: 'reply_${DateTime.now().millisecondsSinceEpoch}',
          authorName: authorName,
          authorRoleLabel: authorRole,
          message: cleanMessage,
          createdAtLabel: _nowLabel(),
        ),
      );

    discussions[index] = post.copyWith(replies: nextReplies);
    notifyListeners();
  }

  void _recordActivity({
    required ActivityType type,
    required String titleId,
    required String titleEn,
  }) {
    activities.insert(
      0,
      ActivityLog(
        id: 'act_${DateTime.now().millisecondsSinceEpoch}_${activities.length}',
        type: type,
        titleId: titleId,
        titleEn: titleEn,
        timestampLabel: _nowLabel(),
      ),
    );
  }

  String _nowLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return 'Aktivitas Umum • ${now.day}/${now.month} $hh:$mm';
  }
}