import 'package:flutter/material.dart';
import 'package:travel_app/views/auth/sign_in_screen.dart';
import 'package:travel_app/services/auth_service.dart';
import 'package:travel_app/views/home/home_screen.dart';

class OnboardingScreen2 extends StatelessWidget {
  const OnboardingScreen2({super.key});

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    final authService = AuthService();
    final result = await authService.signInWithGoogle();

    if (context.mounted) {
      if (result['success'] == true) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      } else {
        if (result['message'] != 'Sign in cancelled by user.') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'])),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset(
            'assets/images/onboarding t2.png',
            fit: BoxFit.cover,
          ),

          // Overlay for readability
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: isDark 
                  ? [
                    const Color(0xF5121212),
                    const Color(0xBF121212),
                    Colors.transparent,
                  ]
                  : [
                    const Color(0xF5FFFFFF),
                    const Color(0xBFFFFFFF),
                    Colors.transparent,
                  ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 45),

                Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF14232B),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Explore the new experience with Tralto',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : const Color(0xFF74848B),
                  ),
                ),

                const SizedBox(height: 30),

                _button(
                  context: context,
                  icon: const Icon(
                    Icons.mail_outline_rounded,
                    size: 21,
                  ),
                  text: 'Continue With Email',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignInScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                _button(
                  context: context,
                  icon: Image.asset(
                    'assets/icons/google.jpg',
                    width: 21,
                    height: 21,
                  ),
                  text: 'Continue With Google',
                  onPressed: () => _handleGoogleSignIn(context),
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
    required BuildContext context,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            foregroundColor: isDark ? Colors.white : const Color(0xFF263238),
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
