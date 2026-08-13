import 'package:flutter/material.dart';
import 'package:travel_app/views/onboarding/OnboardingScreen2.dart';
import 'package:travel_app/services/auth_service.dart';
import 'package:travel_app/views/home/home_screen.dart';

class OnboardingScreen1 extends StatelessWidget {
  const OnboardingScreen1({super.key});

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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark 
              ? [const Color(0xFF00334E), const Color(0xFF001A26)]
              : [const Color(0xFF8ADCF2), const Color(0xFFE9FAFD)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 42),

              // Heading
              Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF102B3A),
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                'Explore the new experience with Tralto',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : const Color(0xFF698793),
                ),
              ),

              const SizedBox(height: 30),

              // Email
              _socialButton(
                context: context,
                icon: Icon(
                  Icons.mail_outline_rounded,
                  size: 21,
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white : const Color(0xFF263238),
                ),
                text: 'Continue With Email',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OnboardingScreen2(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // Facebook
              _socialButton(
                context: context,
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
                context: context,
                icon: Image.asset(
                  'assets/icons/google.jpg',
                  width: 21,
                  height: 21,
                ),
                text: 'Continue With Google',
                onTap: () => _handleGoogleSignIn(context),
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
    required BuildContext context,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            foregroundColor: isDark ? Colors.white : const Color(0xFF263238),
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