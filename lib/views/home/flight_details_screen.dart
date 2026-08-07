import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/flight_card.dart';
import 'package:travel_app/views/home/hotel_details_screen.dart';

class FlightDetailsScreen extends StatelessWidget {
  const FlightDetailsScreen({super.key});

  static const List<Map<String, dynamic>> _flights = [
    {
      'airline': 'American Airlines',
      'price': 160,
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 30m',
      'departureTime': '19:00',
      'arrivalTime': '01:30',
      'departureDate': 'June 07, 2023',
      'arrivalDate': 'June 08, 2023',
    },
    {
      'airline': 'Lufthansa Airlines',
      'price': 150,
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '07h 00m',
      'departureTime': '19:00',
      'arrivalTime': '02:00',
      'departureDate': 'June 07, 2023',
      'arrivalDate': 'June 08, 2023',
    },
    {
      'airline': 'Qatar Airways',
      'price': 210,
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 45m',
      'departureTime': '21:30',
      'arrivalTime': '04:15',
      'departureDate': 'June 07, 2023',
      'arrivalDate': 'June 08, 2023',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F5), // Light grey background
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ================= TOP IMAGE SECTION =================
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  child: Image.asset(
                    'assets/images/lind_boracay.jpeg',
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 20,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 20,
                        color: AppColors.darkHeading,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ================= BOTTOM WHITE CARD =================
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: const BoxDecoration(
                  color: Color(0xFFF2F4F5),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(35),
                    topRight: Radius.circular(35),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 15),
                    
                    // Small drag handle style or header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 40), // Spacer for balance
                        const Text(
                          'Flight Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkHeading,
                          ),
                        ),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.greyBorder),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 18,
                            color: AppColors.darkHeading,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),

                    // Flight List
                    ..._flights.map((flight) => GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HotelDetailsScreen(),
                          ),
                        );
                      },
                      child: FlightCard(flight: flight),
                    )),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
