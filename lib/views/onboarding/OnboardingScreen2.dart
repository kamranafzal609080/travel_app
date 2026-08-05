import 'package:flutter/material.dart';

class OnboardingScreen2 extends StatelessWidget {
  const OnboardingScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset(
            'assets/images/onboarding t2.png',
            fit: BoxFit.cover,
          ),

          // Light overlay at top for readability
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [
                  Color(0xF5FFFFFF),
                  Color(0xBFFFFFFF),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 45),

                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF14232B),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Explore the new experience with Tralto',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF74848B),
                  ),
                ),

                const SizedBox(height: 30),

                _button(
                  icon: const Icon(
                    Icons.mail_outline_rounded,
                    size: 21,
                  ),
                  text: 'Continue With Email',
                  onPressed: () {},
                ),

                const SizedBox(height: 12),

                _button(
                  icon: Image.asset(
                    'assets/icons/google.jpg',
                    width: 21,
                    height: 21,
                  ),
                  text: 'Continue With Google',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _button({
    required Widget icon,
    required String text,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF263238),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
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