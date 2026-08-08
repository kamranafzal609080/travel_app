import 'package:flutter/material.dart';
import 'package:travel_app/views/booking/confirmation_screen.dart';
import 'package:travel_app/views/booking/payment_screen.dart';
import 'hotel_success_screen.dart';

class HotelConfirmationScreen extends StatelessWidget {
  final Map<String, dynamic> hotelData;

  const HotelConfirmationScreen({
    super.key,
    required this.hotelData,
  });

  @override
  Widget build(BuildContext context) {
    return ConfirmationScreen(
      title: 'Confirmation',
      categoryTitle: 'Your Hotel',
      initialPersons: 2,
      pricePerPerson: 60,
      items: [
        {
          'label': 'Date :',
          'value': '08 June, 2023',
          'showEdit': true,
        },
        {
          'label': 'Hotel :',
          'value': hotelData['hotelName'] ?? 'The Enchanted Garden',
          'showEdit': true,
        },
        {
          'label': 'Arragements :',
          'value': '2 Bedroom, Food, Gym, and More',
          'showEdit': true,
        },
      ],
      nextScreen: const PaymentScreen(
        showExtraActions: false,
        nextScreen: HotelSuccessScreen(),
      ),
    );
  }
}
