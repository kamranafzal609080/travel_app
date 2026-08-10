import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/hotel_card.dart';
import 'hotel_details_screen.dart';

class HotelListScreen extends StatelessWidget {
  const HotelListScreen({super.key});

  final List<Map<String, dynamic>> _hotelsData = const [
    {
      'hotelName': 'Sea Beach Hotel',
      'image': 'assets/images/hotel_1.jpeg',
      'price': '90',
      'rating': '4.8',
    },
    {
      'hotelName': 'Great Gravity Hotel',
      'image': 'assets/images/hotel_3.jpeg',
      'price': '120',
      'rating': '4.7',
    },
    {
      'hotelName': 'The Enchanted Garden',
      'image': 'assets/images/hotel_4.jpeg',
      'price': '100',
      'rating': '4.6',
    },
    {
      'hotelName': 'Luxury Resort',
      'image': 'assets/images/hotel_5.jpeg',
      'price': '150',
      'rating': '4.9',
    },
    {
      'hotelName': 'Mountain Lodge',
      'image': 'assets/images/hotel_7.jpeg',
      'price': '85',
      'rating': '4.5',
    },
  ];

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
          'Popular Hotels',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 10, 24, 15),
            child: Text(
              'Result found (120)',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.secondaryGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _hotelsData.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final hotel = _hotelsData[index];
                return HotelCard(
                  image: hotel['image'],
                  hotelName: hotel['hotelName'],
                  price: hotel['price'],
                  rating: hotel['rating'],
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HotelDetailsScreen(
                          hotelData: hotel,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
