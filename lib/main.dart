import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/mascot_provider.dart';
import 'providers/pomodoro_provider.dart';
import 'providers/task_provider.dart';
import 'providers/user_provider.dart';
import 'screens/app_shell.dart';
import 'services/storage_service.dart';

void main() {
  runApp(const QuestListApp());
}

final _storage = StorageService();

class QuestListApp extends StatelessWidget {
  const QuestListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserProvider(_storage)..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(_storage)..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => PomodoroProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => MascotProvider(),
        ),
      ],
      child: const _App(),
    );
  }
}

class _App extends StatelessWidget {
  const _App();

  static const _themeSeeds = {
    'ocean': Color(0xFF0284C7),
    'fire': Color(0xFFEA580C),
    'forest': Color(0xFF16A34A),
  };

  ThemeData _buildTheme(Brightness brightness, Color seedColor) {
    final base = ThemeData(brightness: brightness);
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      ),
      useMaterial3: true,
      textTheme: GoogleFonts.nunitoTextTheme(base.textTheme),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProvider>().profile;
    final seedColor = _themeSeeds[profile.activeThemeKey] ?? const Color(0xFF6750A4);

    return MaterialApp(
      title: 'QuestList',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light, seedColor),
      darkTheme: _buildTheme(Brightness.dark, seedColor),
      themeMode: profile.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const AppShell(),
    );
  }
}
