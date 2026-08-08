import 'package:flutter/material.dart';
import 'package:travel_app/views/home/home_screen.dart';

void main() {
  runApp(const TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tralto',
      home: HomeScreen(),
    );
  }
}
