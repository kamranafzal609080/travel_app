import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'hotel_confirmation_screen.dart';

class HotelDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> hotelData;
  final bool isBookingState;

  const HotelDetailsScreen({
    super.key,
    required this.hotelData,
    this.isBookingState = false,
  });

  @override
  State<HotelDetailsScreen> createState() => _HotelDetailsScreenState();
}

class _HotelDetailsScreenState extends State<HotelDetailsScreen> {
  late bool _isBooking;

  @override
  void initState() {
    super.initState();
    _isBooking = widget.isBookingState;
  }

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
              widget.hotelData['hotelName'] == 'The Enchanted Garden'
                  ? 'assets/images/hotel_3.jpeg'
                  : (widget.hotelData['image'] ?? 'assets/images/hotel_3.jpeg'),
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
                        // HEADER: Title + Rating
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.hotelData['hotelName'] ?? 'The Enchanted Garden',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star,
                              size: 18,
                              color: AppColors.orangeAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.hotelData['rating']?.toString() ?? '4.6',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // LOCATION + PRICE
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Color(0xFFFF685B),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Venezia, Veneto, Italia',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryGrey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '\$${widget.hotelData['price'] ?? '100'}',
                                    style: const TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: '/Night',
                                    style: TextStyle(
                                      color: AppColors.secondaryGrey,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // ================= FACILITY =================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Facility',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text(
                                'See All',
                                style: TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _facilityItem(Icons.hotel, '2 Bedroom'),
                            _facilityItem(Icons.restaurant, 'Food'),
                            _facilityItem(Icons.local_parking, 'Car Parking'),
                            _facilityItem(Icons.fitness_center, 'Gym'),
                          ],
                        ),

                        const SizedBox(height: 35),

                        // ================= ABOUT =================
                        Text(
                          'About Hotel',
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

                        // ================= CONDITIONAL SECTIONS (Screen 45 State) =================
                        if (!_isBooking) ...[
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
                            if (!_isBooking) {
                              setState(() {
                                _isBooking = true;
                              });
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => HotelConfirmationScreen(
                                    hotelData: widget.hotelData,
                                  ),
                                ),
                              );
                            }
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
              icon: Icons.arrow_back,
              onTap: () => Navigator.pop(context),
            ),
          ),

          // ================= BOOKMARK BUTTON =================
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 20,
            child: _bookmarkButton(),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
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

  Widget _bookmarkButton() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.bookmark_border,
        size: 20,
        color: AppColors.primaryBlue,
      ),
    );
  }

  Widget _facilityItem(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark 
                ? const Color(0xFF2C2C2C) : const Color(0xFFF3FAFF),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: AppColors.secondaryGrey,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.secondaryGrey,
          ),
        ),
      ],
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
                    'assets/images/hotel_4.jpeg',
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
                      'assets/images/hotel_5.jpeg',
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
                            'assets/images/hotel_6.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/hotel_7.jpeg',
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
