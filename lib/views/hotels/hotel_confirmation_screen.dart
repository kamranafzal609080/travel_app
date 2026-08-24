import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/views/booking/confirmation_screen.dart';
import 'package:travel_app/views/booking/payment_screen.dart';
import 'hotel_success_screen.dart';

class HotelConfirmationScreen extends StatelessWidget {
  final PackageModel hotel;

  const HotelConfirmationScreen({
    super.key,
    required this.hotel,
  });

  @override
  Widget build(BuildContext context) {
    // Demo dates: tomorrow to day after tomorrow
    final startDate = DateTime.now().add(const Duration(days: 1));
    final endDate = DateTime.now().add(const Duration(days: 2));

    return ConfirmationScreen(
      title: 'Confirmation',
      categoryTitle: 'Your Hotel',
      initialPersons: 2,
      pricePerPerson: hotel.price,
      startDate: startDate,
      endDate: endDate,
      items: [
        {
          'label': 'Date :',
          'value': '${DateFormat('dd MMM').format(startDate)} - ${DateFormat('dd MMM, yyyy').format(endDate)}',
          'showEdit': true,
        },
        {
          'label': 'Hotel :',
          'value': hotel.title,
          'showEdit': true,
        },
        {
          'label': 'Arragements :',
          'value': hotel.included.isNotEmpty 
              ? hotel.included.map((e) => e[0].toUpperCase() + e.substring(1)).join(', ')
              : '2 Bedroom, Food, Gym, and More',
          'showEdit': true,
        },
      ],
      nextScreen: PaymentScreen(
        showExtraActions: false,
        package: hotel,
        startDate: startDate,
        endDate: endDate,
        duration: 1, // 1 night
        guests: 2,
        totalAmount: hotel.price * 2,
        nextScreen: const HotelSuccessScreen(),
      ),
    );
  }
}
