import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/widgets/hotel_card.dart';
import 'package:travel_app/views/hotels/hotel_details_screen.dart';

class SelectHotelScreen extends StatelessWidget {
  const SelectHotelScreen({super.key});

  final List<Map<String, dynamic>> _hotelsData = const [
    {
      'id': 'h1',
      'hotelName': 'Sea Beach Hotel',
      'image': 'assets/images/hotel_1.jpeg',
      'price': 90.0,
      'rating': 4.8,
    },
    {
      'id': 'h2',
      'hotelName': 'Great Gravity Hotel',
      'image': 'assets/images/hotel_3.jpeg',
      'price': 120.0,
      'rating': 4.7,
    },
    {
      'id': 'h3',
      'hotelName': 'The Enchanted Garden',
      'image': 'assets/images/hotel_4.jpeg',
      'price': 100.0,
      'rating': 4.6,
    },
    {
      'id': 'h4',
      'hotelName': 'Luxury Resort',
      'image': 'assets/images/popular_package.jpeg',
      'price': 150.0,
      'rating': 4.9,
    },
    {
      'id': 'h5',
      'hotelName': 'Mountain Lodge',
      'image': 'assets/images/hotel_2.jpeg',
      'price': 85.0,
      'rating': 4.5,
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
          'Select Hotel',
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
            icon: const Icon(Icons.swap_vert_rounded, color: AppColors.primaryBlue),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 15),
            child: Text(
              'Please, book a hotel',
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
                final hotelData = _hotelsData[index];
                final hotel = PackageModel(
                  id: hotelData['id'],
                  title: hotelData['hotelName'],
                  image: hotelData['image'],
                  location: 'Venezia, Veneto, Italia',
                  price: hotelData['price'],
                  rating: hotelData['rating'],
                  category: 'hotel',
                  description: 'A beautiful hotel for your stay.',
                  gallery: [hotelData['image']],
                );

                return HotelCard(
                  image: hotel.image,
                  hotelName: hotel.title,
                  price: hotel.price.toInt().toString(),
                  rating: hotel.rating.toString(),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HotelDetailsScreen(
                          hotel: hotel,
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
