import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'confirmation_screen.dart';

class CheckAvailabilityScreen extends StatefulWidget {
  const CheckAvailabilityScreen({super.key});

  @override
  State<CheckAvailabilityScreen> createState() => _CheckAvailabilityScreenState();
}

class _CheckAvailabilityScreenState extends State<CheckAvailabilityScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark 
          ? const Color(0xFF121212) : const Color(0xFFF2F4F5),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Image Header
            Stack(
              children: [
                Image.asset(
                  'assets/images/popular_package.jpeg',
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.1),
                    ),
                  ),
                ),
              ],
            ),

            // Bottom White Card
            Transform.translate(
              offset: const Offset(0, -50),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    
                    // Header with Close and Title
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Theme.of(context).dividerColor),
                            ),
                            child: Icon(
                              Icons.close,
                              size: 18,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Check Availability',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 36), // To center the title
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Calendar Container
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Theme.of(context).dividerColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Calendar Header
                          Row(
                            children: [
                              Text(
                                'June 2023',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.keyboard_arrow_right, size: 20, color: Theme.of(context).colorScheme.onSurface),
                              const Spacer(),
                              Icon(Icons.keyboard_arrow_left, size: 24, color: Theme.of(context).colorScheme.onSurface),
                              const SizedBox(width: 20),
                              Icon(Icons.keyboard_arrow_right, size: 24, color: Theme.of(context).colorScheme.onSurface),
                            ],
                          ),
                          const SizedBox(height: 25),
                          
                          // Weekdays
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT']
                                .map((day) => Expanded(
                                      child: Center(
                                        child: Text(
                                          day,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFFB0B0B0),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 15),

                          // Days Grid
                          _buildCalendarDays(),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Selection Summary
                    Row(
                      children: [
                        Text(
                          'June 2023 : 4 Days',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {},
                          child: const Text(
                            'Clear Date',
                            style: TextStyle(
                              color: Color(0xFFFF5E5E),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: Color(0xFFFF5E5E),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    PrimaryButton(
                      text: 'Next',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ConfirmationScreen(
                              items: [
                                {
                                  'label': 'Date :',
                                  'value': '07-10 June, 2023',
                                  'showEdit': true,
                                },
                                {
                                  'label': 'Place :',
                                  'value': 'East Evritania, Singapore',
                                },
                                {
                                  'label': 'Flight :',
                                  'value': 'Lufthansa Airlines',
                                  'showEdit': true,
                                },
                                {
                                  'label': 'Hotel :',
                                  'value': 'Swiming Pool Hotel',
                                  'showEdit': true,
                                },
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarDays() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 5,
            crossAxisSpacing: 0,
          ),
          itemCount: 34, // 4 empty + 30 days
          itemBuilder: (context, index) {
            if (index < 4) return const SizedBox();
            int dayNum = index - 3;
            
            bool isSelectedStart = dayNum == 7;
            bool isSelectedEnd = dayNum == 10;
            bool isInRange = dayNum > 7 && dayNum < 10;
            
            return Stack(
              alignment: Alignment.center,
              children: [
                if (isInRange)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    ),
                  ),
                if (isSelectedStart)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: 25,
                      height: 32,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                if (isSelectedEnd)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 25,
                      height: 32,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: (isSelectedStart || isSelectedEnd)
                        ? AppColors.primaryBlue
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      dayNum.toString(),
                      style: TextStyle(
                        fontSize: 13,
                        color: (isSelectedStart || isSelectedEnd)
                            ? Colors.white
                            : const Color(0xFF6B7280),
                        fontWeight: (isSelectedStart || isSelectedEnd)
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        // Tooltip "Not Available On This Days"
        Positioned(
          top: 155,
          left: 40,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFECEC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.error, color: Color(0xFFFF5E5E), size: 12),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Not Available On This Days',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFFF5E5E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
