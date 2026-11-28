class AppStrings {
  final String lang;
  AppStrings(this.lang);

  bool get isId => lang == 'id';
  String get appName => 'TECHFIY';
  String get loginTitle => isId ? 'Masuk ke TECHFIY' : 'Sign in to TECHFIY';
  String get emailLabel => isId ? 'Email / NIM / NIDN' : 'Email / ID Number';
  String get passwordLabel => isId ? 'Kata Sandi' : 'Password';
  String get roleLabel => isId ? 'Masuk sebagai' : 'Sign in as';
  String get roleStudent => isId ? 'Mahasiswa' : 'Student';
  String get roleLecturer => isId ? 'Dosen' : 'Lecturer';
  String get roleAdmin => 'Admin';
  String get loginButton => isId ? 'Masuk' : 'Sign In';

  String get dashboard => 'Dashboard';
  String get kelas => isId ? 'Kelas' : 'Classes';
  String get materi => isId ? 'Materi' : 'Materials';
  String get diskusi => isId ? 'Diskusi' : 'Discussion';
  String get profil => isId ? 'Profil' : 'Profile';
  String get darkMode => isId ? 'Mode Gelap' : 'Dark Mode';
  String get logout => isId ? 'Keluar' : 'Logout';
}