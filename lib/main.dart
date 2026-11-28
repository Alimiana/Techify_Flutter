import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home_shell_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'state/techfiy_controller.dart';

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

  ThemeData _buildTheme(Brightness brightness) {
    const seed = Color(0xFF0E7A5F);
    const fontFamily = 'Inter';
    const fontFallback = [
      'Plus Jakarta Sans',
      'Segoe UI',
      'Arial',
      'sans-serif',
    ];

    final base = ThemeData(
      colorSchemeSeed: seed,
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget activeScreen;
    if (_controller.showSplash) {
      activeScreen = SplashScreen(controller: _controller);
    } else if (_controller.currentUser == null) {
      activeScreen = LoginScreen(controller: _controller);
    } else {
      activeScreen = HomeShellScreen(controller: _controller);
    }

    return MaterialApp(
      title: 'Techfiy',
      debugShowCheckedModeBanner: false,
      themeMode: _controller.themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: activeScreen,
    );
  }
}
