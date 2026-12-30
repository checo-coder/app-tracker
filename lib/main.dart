import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/welcome_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Tracker',
      debugShowCheckedModeBanner: false, // Quita la cinta roja de "DEBUG"
      theme: AppTheme.darkTheme,
      home: const WelcomeScreen(),
    );
  }
}