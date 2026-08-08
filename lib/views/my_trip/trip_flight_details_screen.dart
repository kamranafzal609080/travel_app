import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';

class TripFlightDetailsScreen extends StatelessWidget {
  const TripFlightDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE8E8E8)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close, size: 18),
                ),
              ),
              const Expanded(
                child: Text(
                  'Flight Details',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkHeading,
                  ),
                ),
              ),
              const SizedBox(width: 32), // Balance for close button
            ],
          ),
          const SizedBox(height: 30),

          // Flight Cards
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFFF5E5E), width: 1.2),
              borderRadius: BorderRadius.circular(22),
            ),
            child: FlightTicketCard(
              fromCode: 'NYC',
              fromCity: 'New York',
              toCode: 'SIN',
              toCity: 'Singapore',
              duration: '06h 30m',
              departureTime: '19:00',
              arrivalTime: '01:30',
              date: 'June 07, 2023',
              airlineName: 'American Airlines',
              price: '160',
              onTap: () {},
            ),
          ),
          
          const SizedBox(height: 16),

          FlightTicketCard(
            fromCode: 'NYC',
            fromCity: 'New York',
            toCode: 'SIN',
            toCity: 'Singapore',
            duration: '07h 00m',
            departureTime: '19:00',
            arrivalTime: '02:00',
            date: 'June 07, 2023',
            airlineName: 'Lufthansa Airlines',
            price: '150',
            onTap: () {},
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
