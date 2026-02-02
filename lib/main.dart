import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'utils/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ResumeBuilderApp());
}

class ResumeBuilderApp extends StatefulWidget {
  const ResumeBuilderApp({super.key});

  @override
  State<ResumeBuilderApp> createState() => _ResumeBuilderAppState();
}

class _ResumeBuilderAppState extends State<ResumeBuilderApp> {
  String? _initialToken;
  bool _isDark = false;
  bool _prefsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _initialToken = prefs.getString('jwt_token');
      _isDark = prefs.getBool('isDarkTheme') ?? false;
      _prefsLoaded = true;
    });
  }

  void _toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkTheme', isDark);
    setState(() {
      _isDark = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_prefsLoaded) {
      // Show a splash/loading screen until prefs are loaded
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const Scaffold(
          backgroundColor: Colors.white,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'Resume Builder',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: _initialToken != null
          ? HomeScreen(token: _initialToken!, onThemeChanged: _toggleTheme)
          : LoginScreen(onThemeChanged: _toggleTheme),
    );
  }
}