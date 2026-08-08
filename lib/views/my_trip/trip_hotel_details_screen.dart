import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/hotel_card.dart';

class TripHotelDetailsScreen extends StatelessWidget {
  const TripHotelDetailsScreen({super.key});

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
                  'Hotel Details',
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
          const SizedBox(height: 25),

          // Scrollable List of Hotels
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  HotelCard(
                    image: 'assets/images/mytrip_hotel_1.jpeg',
                    hotelName: 'The Golden Beach',
                    price: '17.25',
                    rating: '4.9',
                    onTap: () {},
                  ),
                  
                  // Second card with red border
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFFF5E5E), width: 1.2),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: HotelCard(
                      image: 'assets/images/mytrip_hotel_2.jpeg',
                      hotelName: 'Swimming Pool Hotel',
                      price: '19.95',
                      rating: '4.8',
                      onTap: () {},
                    ),
                  ),
                  SizedBox(height: 20),
                  HotelCard(
                    image: 'assets/images/mytrip_hotel_3.jpeg',
                    hotelName: 'Mountain View Hotel',
                    price: '15.50',
                    rating: '4.8',
                    onTap: () {},
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
