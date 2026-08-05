import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: SafeArea(
        child: Stack(
          children: [
            // Center Logo
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Temporary custom logo icon
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.flight,
                      color: AppColors.primaryBlue,
                      size: 19,
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Text(
                    'TRALTO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Loading Indicator
            const Positioned(
              left: 0,
              right: 0,
              bottom: 75,
              child: Center(
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: CircularProgressIndicator(
                    strokeWidth: 5,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}