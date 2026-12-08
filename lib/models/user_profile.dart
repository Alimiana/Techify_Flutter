enum AppRole { mahasiswa, dosen, admin }

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String identityNumber;
  final AppRole role;
  final int xp;
  final String subtitleId;
  final String subtitleEn;

  const UserProfile({
    required this.id,
    required this.name,
    required this.role,
    this.email = '',
    this.identityNumber = '',
    this.xp = 0,
    this.subtitleId = 'Peserta Pembelajaran TECHFIY',
    this.subtitleEn = 'TECHFIY Learning Member',
  });

  String roleLabel({required bool isEnglish}) {
    switch (role) {
      case AppRole.mahasiswa:
        return isEnglish ? 'Student' : 'Mahasiswa';
      case AppRole.dosen:
        return isEnglish ? 'Lecturer' : 'Dosen';
      case AppRole.admin:
        return isEnglish ? 'Admin' : 'Admin';
    }
  }

  String defaultName({required bool isEnglish}) {
    switch (role) {
      case AppRole.mahasiswa:
        return isEnglish ? 'Student Account' : 'Akun Mahasiswa';
      case AppRole.dosen:
        return isEnglish ? 'Lecturer Account' : 'Akun Dosen';
      case AppRole.admin:
        return isEnglish ? 'Admin Account' : 'Akun Admin';
    }
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? identityNumber,
    AppRole? role,
    int? xp,
    String? subtitleId,
    String? subtitleEn,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      identityNumber: identityNumber ?? this.identityNumber,
      role: role ?? this.role,
      xp: xp ?? this.xp,
      subtitleId: subtitleId ?? this.subtitleId,
      subtitleEn: subtitleEn ?? this.subtitleEn,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'identityNumber': identityNumber,
      'role': role.name,
      'xp': xp,
      'subtitleId': subtitleId,
      'subtitleEn': subtitleEn,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final roleName = (map['role'] ?? 'mahasiswa').toString();
    final parsedRole = AppRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => AppRole.mahasiswa,
    );

    return UserProfile(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      identityNumber: (map['identityNumber'] ?? '').toString(),
      role: parsedRole,
      xp: (map['xp'] as num?)?.toInt() ?? 0,
      subtitleId: (map['subtitleId'] ?? 'Peserta Pembelajaran TECHFIY')
          .toString(),
      subtitleEn: (map['subtitleEn'] ?? 'TECHFIY Learning Member').toString(),
    );
  }
}
