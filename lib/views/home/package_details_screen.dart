import 'package:flutter/material.dart';
import 'package:travel_app/views/home/flight_details_screen.dart';
import 'package:travel_app/views/home/hotel_details_screen.dart';
import 'package:travel_app/views/home/transport_details_screen.dart';
import 'package:travel_app/views/home/food_details_screen.dart';
import 'package:travel_app/views/booking/check_availability_screen.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';

class PackageDetailsScreen extends StatelessWidget {
  const PackageDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      // ================= BOTTOM BOOK NOW =================
      bottomNavigationBar: SafeArea(
        top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: PrimaryButton(
              text: 'Book Now',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CheckAvailabilityScreen(),
                  ),
                );
              },
            ),
          ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= MAIN IMAGE =================
              Stack(
                children: [
                  Image.asset(
                    'assets/images/lind_boracay.jpeg',
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                  ),

                  Positioned(
                    top: 15,
                    left: 16,
                    child: _circleButton(
                      context: context,
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),

                  Positioned(
                    top: 15,
                    right: 16,
                    child: _circleButton(
                      context: context,
                      icon: Icons.bookmark_border,
                      onTap: () {},
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ================= TITLE =================
                    const Text(
                      'The Lind Boracay Resort',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkHeading,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 15,
                          color: Color(0xFFFF685B),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'The Lind Boracay, Boracay',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.secondaryGrey,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          '\$500/person',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Rating
                    const Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 15,
                          color: AppColors.orangeAccent,
                        ),
                        SizedBox(width: 4),
                        Text(
                          '4.8',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 5),
                        Text(
                          '(2.4K Reviews)',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.secondaryGrey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // ================= CHECK AVAILABILITY =================
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CheckAvailabilityScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColors.primaryBlue,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Check Availability',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ================= ABOUT =================
                    _heading('About Trip'),

                    const SizedBox(height: 10),

                    const Text(
                      'The Lind Boracay Resort has been selected as one '
                      'of the best places for your perfect holiday. Enjoy '
                      'beautiful views, comfortable accommodation and '
                      'an unforgettable travel experience.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.6,
                        color: Color(0xFF7C858A),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ================= INCLUDED =================
                    _heading("What's Included?"),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _includedItem(
                          context: context,
                          icon: Icons.flight,
                          text: 'Flight',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const FlightDetailsScreen(),
                              ),
                            );
                          },
                        ),
                        _includedItem(
                          context: context,
                          icon: Icons.directions_car_outlined,
                          text: 'Transfer',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TransportDetailsScreen(),
                              ),
                            );
                          },
                        ),
                        _includedItem(
                          context: context,
                          icon: Icons.hotel_outlined,
                          text: 'Hotel',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const HotelDetailsScreen(),
                              ),
                            );
                          },
                        ),
                        _includedItem(
                          context: context,
                          icon: Icons.restaurant_outlined,
                          text: 'Food',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const FoodDetailsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // ================= IMAGES =================
                    _heading('Images and Videos'),

                    const SizedBox(height: 14),

                    SizedBox(
                      height: 80,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _galleryImage('assets/images/gallery_1.jpeg'),
                          _galleryImage('assets/images/gallery_2.jpeg'),
                          _videoThumbnail('assets/images/gallery_3.jpeg'),
                          _galleryImage('assets/images/gallery_3.jpeg'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Center(
                      child: TextButton(
                        onPressed: () {},
                        child: const Text(
                          'See all 16 Photos',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ================= MAP =================
                    _heading('Check in Map'),

                    const SizedBox(height: 14),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.asset(
                            'assets/images/map.jpeg',
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // HELPERS
  // =====================================================

  Widget _heading(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.darkHeading,
      ),
    );
  }

  Widget _circleButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: AppColors.darkHeading,
        ),
      ),
    );
  }

  Widget _includedItem({
    required BuildContext context,
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF3FAFF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF697277),
            ),
          ),
        ],
      ),
    );
  }

  Widget _galleryImage(String image) {
    return Container(
      width: 95,
      margin: const EdgeInsets.only(right: 9),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          image,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _videoThumbnail(String image) {
    return Container(
      width: 95,
      margin: const EdgeInsets.only(right: 9),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              image,
              fit: BoxFit.cover,
            ),
            Container(
              color: Colors.black.withValues(alpha: 0.20),
            ),
            const Center(
              child: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.play_arrow,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
