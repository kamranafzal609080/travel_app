import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/booking_model.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/services/booking_service.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'add_new_card_screen.dart';
import 'scan_card_screen.dart';
import 'booking_success_screen.dart';

class SavedCardScreen extends StatefulWidget {
  final Widget? nextScreen;
  final PackageModel? package;
  final int guests;
  final double totalAmount;

  const SavedCardScreen({
    super.key,
    this.nextScreen,
    this.package,
    this.guests = 1,
    this.totalAmount = 0,
  });

  @override
  State<SavedCardScreen> createState() => _SavedCardScreenState();
}

class _SavedCardScreenState extends State<SavedCardScreen> {
  bool _isLoading = false;

  Future<void> _processBooking(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to book.')),
      );
      return;
    }

    if (widget.package == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid package data.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bookingService = BookingService();
      
      // Check availability first (MVP)
      final isAvailable = await bookingService.checkAvailability(widget.package!.id);
      if (!isAvailable) {
        if (!context.mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This package is currently unavailable.')),
        );
        return;
      }

      final bookingId = FirebaseFirestore.instance.collection('bookings').doc().id;
      final booking = BookingModel(
        id: bookingId,
        userId: user.uid,
        packageId: widget.package!.id,
        packageTitle: widget.package!.title,
        packageImage: widget.package!.image,
        location: widget.package!.location,
        bookingType: 'package',
        paymentMethod: 'Visa Card (3090)',
        duration: 3,
        startDate: DateTime.now().add(const Duration(days: 7)),
        endDate: DateTime.now().add(const Duration(days: 10)),
        guests: widget.guests,
        price: widget.package!.price,
        totalAmount: widget.totalAmount > 0 ? widget.totalAmount : widget.package!.price * widget.guests,
        bookingStatus: 'confirmed',
        paymentStatus: 'paid',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await bookingService.createBooking(booking);

      if (!context.mounted) return;
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => widget.nextScreen ?? const BookingSuccessScreen(),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!context.mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Payment',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ScanCardScreen()),
            ),
            icon: const Icon(Icons.qr_code_scanner, color: Color(0xFFFFB547)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Method',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AddNewCardScreen()),
                  ),
                  child: const Text(
                    'Add New Card',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Saved VISA Card
            Container(
              width: double.infinity,
              height: 195,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF4FE0E0),
                    Color(0xFFB8F0D0),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4FE0E0).withValues(alpha: 0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'VISA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    '● ● ● ●   ● ● ● ●   ● ● ● ●   3090',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'EXP DATE',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '09/24',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'CVV NUM',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '657',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 35),
            const Text(
              'Voucher',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.darkHeading,
              ),
            ),
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'APPLIED VOUCHER CODE',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.secondaryGrey,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: const Icon(Icons.close, size: 14, color: AppColors.secondaryGrey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Lindborcay',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C875),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          '20% off',
                          style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 60),
            PrimaryButton(
              text: 'Confirm',
              isLoading: _isLoading,
              onPressed: _isLoading ? null : () => _processBooking(context),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
