import 'package:flutter/material.dart';
import 'package:travel_app/views/auth/sign_in_screen.dart';
import 'package:travel_app/views/home/home_screen.dart';
import 'package:travel_app/views/onboarding/OnboardingScreen2.dart';
import 'package:travel_app/views/onboarding/onboarding_screen_1.dart';
import 'views/splash/splash_screen.dart';

void main() {
  runApp(const TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tralto',
      home:  HomeScreen(),
    );
  }
}