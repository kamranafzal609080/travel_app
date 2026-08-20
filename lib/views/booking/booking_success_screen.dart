import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/booking_model.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'package:travel_app/views/home/home_screen.dart';

class BookingSuccessScreen extends StatelessWidget {
  final String successTitle;
  final String successMessage;
  final VoidCallback? onViewReceipt;
  final BookingModel? booking;

  const BookingSuccessScreen({
    super.key,
    this.successTitle = 'Congratulations!',
    this.successMessage = 'Your tour has been booked! You will\nget your tickets on your mail or\ncheck your profile.',
    this.onViewReceipt,
    this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.5),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              // Success Icon with decorative elements
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? const Color(0xFF2C2C2C) : const Color(0xFFF3FAFF),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(
                      color: AppColors.successGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  // Decorative confetti (simplified with icons)
                  const Positioned(top: 0, left: 0, child: Icon(Icons.star, color: Color(0xFF8ADCF2), size: 16)),
                  const Positioned(top: 10, right: 5, child: Icon(Icons.circle, color: Color(0xFFFFB547), size: 8)),
                  const Positioned(bottom: 5, left: 10, child: Icon(Icons.square, color: AppColors.successGreen, size: 8)),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                successTitle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                successMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.secondaryGrey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: 'Go Back Home',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: TextButton(
                  onPressed: onViewReceipt ?? () {
                    // EReceipt deleted as per task
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).brightness == Brightness.dark 
                        ? const Color(0xFF2C2C2C) : const Color(0xFFF3FAFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'View E-Receipt',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
