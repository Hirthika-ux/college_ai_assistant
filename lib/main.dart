import 'package:flutter/material.dart';
import 'themes/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'College AI Assistant',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: currentMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
