import 'package:flutter/material.dart';

class OnboardingScreen1 extends StatelessWidget {
  const OnboardingScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8ADCF2),
              Color(0xFFE9FAFD),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 42),

              // Heading
              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF102B3A),
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              const Text(
                'Explore the new experience with Tralto',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF698793),
                ),
              ),

              const SizedBox(height: 30),

              // Email
              _socialButton(
                icon: const Icon(
                  Icons.mail_outline_rounded,
                  size: 21,
                  color: Color(0xFF263238),
                ),
                text: 'Continue With Email',
                onTap: () {
                  // Login screen later
                },
              ),

              const SizedBox(height: 12),

              // Facebook
              _socialButton(
                icon: Image.asset(
                  'assets/icons/facebook.png',
                  width: 21,
                  height: 21,
                ),
                text: 'Continue With Facebook',
                onTap: () {},
              ),

              const SizedBox(height: 12),

              // Google
              _socialButton(
                icon: Image.asset(
                  'assets/icons/google.jpg',
                  width: 21,
                  height: 21,
                ),
                text: 'Continue With Google',
                onTap: () {},
              ),

              const SizedBox(height: 10),

              // Main Illustration
              Expanded(
                child: Image.asset(
                  'assets/images/onboarding_1.jpeg',
                  width: double.infinity,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialButton({
    required Widget icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF263238),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 12),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}