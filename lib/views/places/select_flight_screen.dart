import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';
import 'select_hotel_screen.dart';

class SelectFlightScreen extends StatelessWidget {
  const SelectFlightScreen({super.key});

  final List<Map<String, String>> _flightsData = const [
    {
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 30m',
      'departureTime': '19:00',
      'arrivalTime': '01:30',
      'date': 'June 07, 2023',
      'airlineName': 'American Airlines',
      'price': '160',
    },
    {
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '07h 00m',
      'departureTime': '19:00',
      'arrivalTime': '02:00',
      'date': 'June 07, 2023',
      'airlineName': 'Lufthansa Airlines',
      'price': '150',
    },
    {
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 00m',
      'departureTime': '19:00',
      'arrivalTime': '01:00',
      'date': 'June 07, 2023',
      'airlineName': 'American Airlines',
      'price': '160',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.darkHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Select Flight',
          style: TextStyle(
            color: AppColors.darkHeading,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune_rounded, color: AppColors.primaryBlue),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        itemCount: _flightsData.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final flight = _flightsData[index];
          return FlightTicketCard(
            fromCode: flight['fromCode']!,
            fromCity: flight['fromCity']!,
            toCode: flight['toCode']!,
            toCity: flight['toCity']!,
            duration: flight['duration']!,
            departureTime: flight['departureTime']!,
            arrivalTime: flight['arrivalTime']!,
            date: flight['date']!,
            airlineName: flight['airlineName']!,
            price: flight['price']!,
            cutoutColor: const Color(0xFFF8F9FB),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SelectHotelScreen(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
