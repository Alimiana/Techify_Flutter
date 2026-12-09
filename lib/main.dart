import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'models/user_profile.dart';
import 'screens/home_shell_screen.dart';
import 'screens/lecturer/lecturer_shell_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'state/techfiy_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const TechfiyApp());
}

class TechfiyApp extends StatefulWidget {
  const TechfiyApp({super.key});

  @override
  State<TechfiyApp> createState() => _TechfiyAppState();
}

class _TechfiyAppState extends State<TechfiyApp> {
  final TechfiyController _controller = TechfiyController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget activeScreen;
    if (_controller.showSplash) {
      activeScreen = SplashScreen(controller: _controller);
    } else if (_controller.currentUser == null) {
      activeScreen = LoginScreen(controller: _controller);
    } else if (_controller.currentUser!.role == AppRole.dosen) {
      activeScreen = LecturerShellScreen(controller: _controller);
    } else {
      activeScreen = HomeShellScreen(controller: _controller);
    }

    return MaterialApp(
      title: 'Techfiy',
      debugShowCheckedModeBanner: false,
      themeMode: _controller.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: activeScreen,
    );
  }
}
