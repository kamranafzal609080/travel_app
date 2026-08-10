import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'select_flight_screen.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> placeData;
  final bool isBookingState;

  const PlaceDetailsScreen({
    super.key,
    required this.placeData,
    this.isBookingState = false,
  });

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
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
            child: Image.asset(
              widget.placeData['image'],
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
                        // HEADER: Title + Bookmark
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.placeData['title'],
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            _bookmarkButton(context),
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
                              widget.placeData['location'],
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
                              widget.placeData['rating'].toString(),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 35),

                        // ================= ABOUT =================
                        Text(
                          'About ${widget.placeData['title'].split(' ').take(2).join(' ')}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Venice is a city in north-eastern Italy and the capital '
                          'of the Veneto region. It is built on a group of 118 small '
                          'islands that are separated by canals and linked by '
                          'over 400 bridges.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Color(0xFF7C858A),
                          ),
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

                        // ================= CONDITIONAL SECTIONS (Only for Screen 41 / NOT Booking State) =================
                        if (!widget.isBookingState) ...[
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
                            child: Image.asset(
                              'assets/images/map.jpeg',
                              width: double.infinity,
                              height: 160,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],

                        // ================= BOOK NOW BUTTON =================
                        PrimaryButton(
                          text: 'Book Now',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SelectFlightScreen(),
                              ),
                            );
                          },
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
    required IconData icon,
    required VoidCallback onTap,
    required BuildContext context,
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

  Widget _bookmarkButton(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor, width: 1.5),
      ),
      child: const Icon(
        Icons.bookmark_border,
        size: 18,
        color: AppColors.primaryBlue,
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
                    'assets/images/gallery_1.jpeg',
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
                      'assets/images/gallery_2.jpeg',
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
                            'assets/images/package_1.jpeg',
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
