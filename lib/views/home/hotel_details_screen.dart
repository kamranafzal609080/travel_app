import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/hotel_card.dart';

class HotelDetailsScreen extends StatelessWidget {
  const HotelDetailsScreen({super.key});

  static const List<Map<String, dynamic>> _hotels = [
    {
      'hotelName': 'Sea Beach Hotel',
      'image': 'assets/images/hotel_1.jpeg',
      'price': '17.25',
      'rating': '4.9',
    },
    {
      'hotelName': 'Swimming Pool Hotel',
      'image': 'assets/images/hotel_2.jpeg',
      'price': '19.95',
      'rating': '4.8',
    },
    {
      'hotelName': 'Mountain View Hotel',
      'image': 'assets/images/hotel_1.jpeg',
      'price': '15.50',
      'rating': '4.8',
    },
    {
      'hotelName': 'Green Valley Resort',
      'image': 'assets/images/hotel_2.jpeg',
      'price': '22.00',
      'rating': '4.7',
    },
    {
      'hotelName': 'Skyline Luxury Hotel',
      'image': 'assets/images/hotel_1.jpeg',
      'price': '35.00',
      'rating': '5.0',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F5),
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
                    'assets/images/popular_package.jpeg',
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
                    
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 40),
                        const Text(
                          'Hotel Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkHeading,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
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
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 25),

                    // Hotel List
                    ..._hotels.map((hotel) => HotelCard(
                      image: hotel['image'],
                      hotelName: hotel['hotelName'],
                      price: hotel['price'],
                      rating: hotel['rating'],
                      onTap: () {
                        // Navigate to next screen or details
                      },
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
