import 'package:flutter/material.dart';
import 'package:travel_app/views/splash/splash_screen.dart';
import 'package:travel_app/core/theme/app_theme.dart';
import 'package:travel_app/core/theme/theme_manager.dart';

void main() {
  runApp(const TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeManager(),
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Tralto',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeManager().themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
