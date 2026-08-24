import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/models/flight_model.dart';
import 'package:travel_app/models/booking_model.dart';
import 'package:travel_app/services/booking_service.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'booking_success_screen.dart';
import 'add_new_card_screen.dart';
import 'scan_card_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Widget? nextScreen;
  final bool showExtraActions;
  final PackageModel? package;
  final FlightModel? flight;
  final String? seat;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? duration;
  final int guests;
  final double totalAmount;

  const PaymentScreen({
    super.key,
    this.nextScreen,
    this.showExtraActions = true,
    this.package,
    this.flight,
    this.seat,
    this.startDate,
    this.endDate,
    this.duration,
    this.guests = 1,
    this.totalAmount = 0,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final BookingService _bookingService = BookingService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String selectedMethod = 'Apple Pay';
  bool _isLoading = false;
  Map<String, dynamic>? _savedCard;

  Future<void> _onPay() async {
    if (widget.totalAmount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid payment amount.')));
      return;
    }

    if (selectedMethod.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method.')),
      );
      return;
    }

    final user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not authenticated. Please login again.'),
        ),
      );
      return;
    }

    // Must have either package or flight
    if (widget.package == null && widget.flight == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking information is missing.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bookingId = FirebaseFirestore.instance
          .collection('bookings')
          .doc()
          .id;

      String finalPaymentMethod = selectedMethod;
      if (selectedMethod == 'Card' && _savedCard != null) {
        finalPaymentMethod =
            '${_savedCard!['cardType']} Card (${_savedCard!['maskedNumber'].split(' ').last})';
      } else if (selectedMethod == 'Card') {
        finalPaymentMethod = 'Visa Card (9581)'; // Default demo
      }

      BookingModel booking;

      if (widget.package != null) {
        booking = BookingModel(
          id: bookingId,
          userId: user.uid,
          packageId: widget.package!.id,
          packageTitle: widget.package!.title,
          packageImage: widget.package!.image,
          location: widget.package!.location,
          bookingType: widget.package!.category == 'hotel'
              ? 'hotel'
              : 'package',
          paymentMethod: finalPaymentMethod,
          duration: widget.duration ?? 0,
          startDate: widget.startDate ?? DateTime.now(),
          endDate: widget.endDate ?? DateTime.now(),
          guests: widget.guests,
          price: widget.package!.price,
          totalAmount: widget.totalAmount,
          bookingStatus: 'confirmed',
          paymentStatus: 'paid',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      } else {
        // ================= FLIGHT BOOKING =================

        final flight = widget.flight!;

        booking = BookingModel(
          id: bookingId,
          userId: user.uid,

          // Basic booking information
          packageId: flight.id,
          packageTitle: flight.airlineName,
          packageImage: flight.airlineLogo,
          location: '${flight.fromCity} to ${flight.toCity}',

          bookingType: 'flight',
          paymentMethod: finalPaymentMethod,

          // Flight is considered a one-day booking
          duration: 1,
          startDate: flight.date,
          endDate: flight.date,

          guests: widget.guests,

          price: flight.price,
          totalAmount: widget.totalAmount,

          bookingStatus: 'confirmed',
          paymentStatus: 'paid',

          // ================= FLIGHT DETAILS =================
          fromCode: flight.fromCode,
          fromCity: flight.fromCity,

          toCode: flight.toCode,
          toCity: flight.toCity,

          departureTime: flight.departureTime,
          arrivalTime: flight.arrivalTime,

          airlineName: flight.airlineName,
          airlineLogo: flight.airlineLogo,

          flightClass: flight.flightClass,
          flightNo: flight.flightNo,
          gate: flight.gate,

          // Selected seat
          seat: widget.seat,

          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }

      await _bookingService.createBooking(booking);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                widget.nextScreen ?? BookingSuccessScreen(booking: booking),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _addNewCard() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddNewCardScreen()),
    );
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _savedCard = result;
        selectedMethod = 'Card';
      });
    }
  }

  void _scanCard() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ScanCardScreen()),
    );
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _savedCard = result;
        selectedMethod = 'Card';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedAmount = widget.totalAmount
        .toInt()
        .toString()
        .replaceAllMapped(
          RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"),
          (Match m) => "${m[1]},",
        );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: _circleButton(
            icon: Icons.arrow_back,
            onTap: () => Navigator.pop(context),
          ),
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
          if (widget.showExtraActions)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: IconButton(
                onPressed: _scanCard,
                icon: const Icon(
                  Icons.qr_code_scanner,
                  color: Color(0xFFFFB547),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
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
                    if (widget.showExtraActions)
                      GestureDetector(
                        onTap: _addNewCard,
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
                const SizedBox(height: 25),

                _methodTile(
                  title: 'Apple Pay',
                  icon: Icons.apple,
                  iconColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                ),
                _methodTile(
                  title: 'PayPal',
                  icon: Icons.payment,
                  iconColor: const Color(0xFF003087), // PayPal Blue
                ),
                _methodTile(
                  title: 'Google Pay',
                  icon: Icons.g_mobiledata,
                  iconColor: const Color(0xFF4285F4), // Google Blue
                ),

                const SizedBox(height: 10),

                // Pay by Debit/Credit Card
                GestureDetector(
                  onTap: () => setState(() => selectedMethod = 'Card'),
                  child: Row(
                    children: [
                      Radio<String>(
                        value: 'Card',
                        groupValue: selectedMethod,
                        onChanged: (val) =>
                            setState(() => selectedMethod = val!),
                        activeColor: AppColors.primaryBlue,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Pay by Debit/ Credit Card',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                // Card Preview (Saved or Scanned)
                GestureDetector(
                  onTap: () => setState(() => selectedMethod = 'Card'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selectedMethod == 'Card'
                            ? AppColors.primaryBlue
                            : Theme.of(context).dividerColor,
                        width: selectedMethod == 'Card' ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.credit_card,
                          color:
                              _savedCard != null &&
                                  _savedCard!['cardType'] == 'Visa'
                              ? const Color(0xFF1A1F71)
                              : const Color(0xFFFFB547),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _savedCard != null
                              ? _savedCard!['maskedNumber']
                              : '● ● ● ●   ● ● ● ●   ● ● ● ●   9581',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                Text(
                  'Add Voucher',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 15),

                Container(
                  height: 56,
                  padding: const EdgeInsets.only(left: 20, right: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF2C2C2C)
                        : const Color(0xFFF8F9FB),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'VOUCHER CODE',
                            hintStyle: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryGrey,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB547),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Center(
                            child: Text(
                              'Apply',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),

                PrimaryButton(
                  text: _isLoading ? 'Processing...' : 'Pay \$$formattedAmount',
                  onPressed: _isLoading ? null : _onPay,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _methodTile({
    required String title,
    required IconData icon,
    required Color iconColor,
  }) {
    bool isSelected = selectedMethod == title;
    return GestureDetector(
      onTap: () => setState(() => selectedMethod = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue
                : Theme.of(context).dividerColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: iconColor),
            const SizedBox(width: 15),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryBlue
                      : const Color(0xFFD9D9D9),
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
