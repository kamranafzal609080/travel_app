import 'package:flutter/material.dart';
import 'package:travel_app/views/booking/booking_success_screen.dart';

class HotelSuccessScreen extends StatelessWidget {
  const HotelSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BookingSuccessScreen(
      successTitle: 'Congratulations!',
      successMessage: 'Your hotel has been booked! You will\nget your tickets on your mail or\ncheck your profile.',
    );
  }
}
