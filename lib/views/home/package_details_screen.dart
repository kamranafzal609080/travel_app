import 'package:flutter/material.dart';

class PackageDetailsScreen extends StatelessWidget {
  const PackageDetailsScreen({super.key});

  static const Color primaryBlue = Color(0xFF129CF3);
  static const Color darkText = Color(0xFF17242C);
  static const Color orange = Color(0xFFFFB547);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Bottom Book Now
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          color: Colors.white,
          child: GestureDetector(
            onTap: () {
              // Booking screen later
            },
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF3AB8FA),
                    Color(0xFF0798F5),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Book Now',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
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
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),

                  Positioned(
                    top: 15,
                    right: 16,
                    child: _circleButton(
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
                        color: darkText,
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
                            color: Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '\$500/person',
                          style: TextStyle(
                            fontSize: 12,
                            color: primaryBlue,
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
                          color: orange,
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
                            color: Colors.grey,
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
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: primaryBlue,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Check Availability',
                          style: TextStyle(
                            color: primaryBlue,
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
                          Icons.flight,
                          'Flight',
                        ),
                        _includedItem(
                          Icons.directions_car_outlined,
                          'Transfer',
                        ),
                        _includedItem(
                          Icons.hotel_outlined,
                          'Hotel',
                        ),
                        _includedItem(
                          Icons.restaurant_outlined,
                          'Food',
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
                          _galleryImage(
                            'assets/images/gallery_1.jpeg',
                          ),
                          _galleryImage(
                            'assets/images/gallery_2.jpeg',
                          ),

                          // Video style thumbnail
                          _videoThumbnail(
                            'assets/images/gallery_3.jpeg',
                          ),

                          _galleryImage(
                            'assets/images/gallery_3.jpeg',
                          ),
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
                            color: primaryBlue,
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
                              color: primaryBlue,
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
        color: darkText,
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
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: darkText,
        ),
      ),
    );
  }

  Widget _includedItem(
      IconData icon,
      String text,
      ) {
    return Column(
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
            color: primaryBlue,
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
                  color: primaryBlue,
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