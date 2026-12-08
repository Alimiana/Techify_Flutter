import 'package:cloud_firestore/cloud_firestore.dart';

class TechifyRoleService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Menyinkronkan data user saat login ke koleksi `users/{email}`
  /// Jika email sudah didaftarkan Admin sebelumnya, role dari Firestore yang dipakai.
  static Future<String> syncUserOnLogin({
    required String email,
    required String name,
    required String defaultRole, // 'mahasiswa' | 'dosen' | 'admin'
  }) async {
    final docId = email.trim().toLowerCase();
    if (docId.isEmpty) return defaultRole;

    final userRef = _db.collection('users').doc(docId);
    final snap = await userRef.get();

    if (snap.exists) {
      final data = snap.data() ?? {};
      final existingRole = (data['role'] ?? defaultRole).toString();
      await userRef.update({
        'name': name.trim().isNotEmpty ? name.trim() : (data['name'] ?? 'User'),
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
      return existingRole;
    } else {
      // Otomatis jadikan 'admin' jika email mengandung kata 'admin', selain itu sesuai defaultRole
      final assignedRole = docId.contains('admin') ? 'admin' : defaultRole;
      await userRef.set({
        'email': docId,
        'name': name.trim().isNotEmpty ? name.trim() : docId.split('@').first,
        'role': assignedRole,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
      return assignedRole;
    }
  }

  /// Stream real-time untuk memantau role user yang sedang login
  static Stream<String> watchUserRole(
    String email, {
    String fallback = 'mahasiswa',
  }) {
    final docId = email.trim().toLowerCase();
    if (docId.isEmpty) return Stream.value(fallback);

    return _db.collection('users').doc(docId).snapshots().map((snap) {
      if (!snap.exists) return fallback;
      return (snap.data()?['role'] ?? fallback).toString();
    });
  }
}
