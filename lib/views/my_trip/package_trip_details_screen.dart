import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'trip_flight_details_screen.dart';
import 'trip_hotel_modal.dart';

class PackageTripDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> packageData;

  const PackageTripDetailsScreen({
    super.key,
    required this.packageData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // ================= BACKGROUND IMAGE =================
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: packageData['image'].startsWith('assets/')
                ? Image.asset(
                    packageData['image'],
                    height: 400,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    packageData['image'],
                    height: 400,
                    fit: BoxFit.cover,
                  ),
          ),

          // ================= CONTENT CARD =================
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 340), // Offset for overlap
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(45),
                        topRight: Radius.circular(45),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HEADER: Title + Bookmark/Action
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                'Jammu And Kashmir',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            _actionButton(),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // LOCATION + AVATARS + RATING
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Color(0xFFFF685B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              packageData['name'] ?? 'Jammu Kashmir',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryGrey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            // Profile Avatars
                            SizedBox(
                              width: 80,
                              height: 28,
                              child: Stack(
                                children: [
                                  _avatar('assets/images/hotel_1.jpeg', 0),
                                  _avatar('assets/images/hotel_2.jpeg', 16),
                                  _avatar('assets/images/popular_package.jpeg', 32),
                                  Positioned(
                                    left: 48,
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: AppColors.orangeAccent,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          '5K+',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 7,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: AppColors.orangeAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              packageData['rating'] ?? '4.8',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // FLIGHT INFO
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Flight :',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              '07 June, 10:00 AM GST, 2023',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.secondaryGrey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 35),

                        // ================= ABOUT TRIP =================
                        Text(
                          'About Trip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Kashmir was a region formerly administered by India '
                          'as a state from 1952 to 2019, constituting the southern '
                          'and southeastern portion of the larger Kashmir region '
                          'which has been the subject of dispute between India, '
                          'Pakistan and China since the mid-20th century.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Color(0xFF7C858A),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // ================= WHAT'S INCLUDED =================
                        Text(
                          "What's Included?",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _includedItem(
                              context: context,
                              icon: Icons.flight,
                              text: 'Flight',
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => const TripFlightDetailsScreen(),
                                );
                              },
                            ),
                            _includedItem(
                              context: context,
                              icon: Icons.directions_car_outlined,
                              text: 'Transfer',
                            ),
                            _includedItem(
                              context: context,
                              icon: Icons.hotel_outlined,
                              text: 'Hotel',
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => const TripHotelModal(),
                                );
                              },
                            ),
                            _includedItem(
                              context: context,
                              icon: Icons.restaurant_outlined,
                              text: 'Food',
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // ================= IMAGES AND VIDEOS =================
                        Text(
                          'Image and Videos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 15),

                        _galleryLayout(),

                        const SizedBox(height: 25),

                        Center(
                          child: Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness == Brightness.dark 
                                  ? const Color(0xFF2C2C2C) : const Color(0xFFF3FAFF),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextButton(
                              onPressed: () {},
                              child: const Text(
                                'See all 200+ Photos',
                                style: TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 35),

                        // ================= CHECK IN MAP =================
                        Text(
                          'Check in Map',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 15),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                'assets/images/map.jpeg',
                                width: double.infinity,
                                height: 160,
                                fit: BoxFit.cover,
                              ),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryBlue,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.location_on,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),

                        // ================= CANCEL BUTTON =================
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () {
                              // Cancel logic placeholder
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFECEC),
                              foregroundColor: const Color(0xFFFF5E5E),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                            ),
                            child: const Text(
                              'Cancel This Trip',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ================= BACK BUTTON =================
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: _circleButton(
              context: context,
              icon: Icons.arrow_back,
              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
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
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _actionButton() {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.bookmark_border,
        size: 18,
        color: Colors.white,
      ),
    );
  }

  Widget _avatar(String asset, double left) {
    return Positioned(
      left: left,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          image: DecorationImage(
            image: AssetImage(asset),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _includedItem({
    required BuildContext context,
    required IconData icon,
    required String text,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark 
                  ? const Color(0xFF2C2C2C) : const Color(0xFFF3FAFF),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryBlue,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF697277),
            ),
          ),
        ],
      ),
    );
  }

  Widget _galleryLayout() {
    return SizedBox(
      height: 140,
      child: Row(
        children: [
          // Left Large Video Thumbnail
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/mytrip_3.jpeg',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    color: Colors.black.withValues(alpha: 0.15),
                  ),
                  const Center(
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.play_arrow,
                        color: AppColors.primaryBlue,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Right Column
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      'assets/images/mytrip_4.jpeg',
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/gallery_3.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/mytrip_2.jpeg',
                            fit: BoxFit.cover,
                          ),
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
    );
  }
}
