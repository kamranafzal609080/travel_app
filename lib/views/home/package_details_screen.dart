import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/views/home/flight_details_screen.dart';
import 'package:travel_app/views/hotels/hotel_details_screen.dart';
import 'package:travel_app/views/home/transport_details_screen.dart';
import 'package:travel_app/views/home/food_details_screen.dart';
import 'package:travel_app/views/booking/check_availability_screen.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';

class PackageDetailsScreen extends StatefulWidget {
  final bool isBookingState;
  final PackageModel? package;

  const PackageDetailsScreen({
    super.key,
    this.isBookingState = false,
    this.package,
  });

  @override
  State<PackageDetailsScreen> createState() => _PackageDetailsScreenState();
}

class _PackageDetailsScreenState extends State<PackageDetailsScreen> {
  bool _isSaved = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
  }

  // ============================================================
  // CHECK IF PACKAGE IS ALREADY SAVED
  // ============================================================

  Future<void> _checkIfSaved() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || widget.package == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('saved')
          .doc('${user.uid}_${widget.package!.id}')
          .get();

      if (!mounted) return;

      setState(() {
        _isSaved = doc.exists;
      });
    } catch (e) {
      debugPrint('Error checking saved package: $e');
    }
  }

  // ============================================================
  // SAVE / UNSAVE PACKAGE
  // ============================================================

  Future<void> _toggleBookmark() async {
    final user = FirebaseAuth.instance.currentUser;
    final pkg = widget.package;

    if (user == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to save packages.'),
        ),
      );

      return;
    }

    if (pkg == null || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final docRef = FirebaseFirestore.instance
        .collection('saved')
        .doc('${user.uid}_${pkg.id}');

    try {
      if (_isSaved) {
        // ------------------------------------------------------
        // REMOVE FROM SAVED
        // ------------------------------------------------------

        await docRef.delete();

        if (!mounted) return;

        setState(() {
          _isSaved = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Package removed from Saved.'),
          ),
        );
      } else {
        // ------------------------------------------------------
        // SAVE PACKAGE
        // ------------------------------------------------------

        await docRef.set({
          'userId': user.uid,
          'itemId': pkg.id,
          'itemType': 'package',

          'title': pkg.title,
          'image': pkg.image,
          'location': pkg.location,

          'price': pkg.price,
          'rating': pkg.rating,

          'description': pkg.description,
          'gallery': pkg.gallery,

          'latitude': pkg.latitude,
          'longitude': pkg.longitude,

          'createdAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        setState(() {
          _isSaved = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Package saved successfully.'),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error updating saved package: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update saved package: $e',
          ),
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.package == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('Package data not found.'),
        ),
      );
    }

    final pkg = widget.package!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // ======================================================
          // BACKGROUND IMAGE
          // ======================================================

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildImage(
              pkg.image,
              height: 400,
            ),
          ),

          // ======================================================
          // CONTENT
          // ======================================================

          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 340),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(45),
                        topRight: Radius.circular(45),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      24,
                      30,
                      24,
                      30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ==================================================
                        // HEADER
                        // ==================================================

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                pkg.title,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                            ),

                            const SizedBox(width: 15),

                            _bookmarkButton(context),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // ==================================================
                        // LOCATION + PRICE
                        // ==================================================

                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Color(0xFFFF685B),
                            ),

                            const SizedBox(width: 4),

                            Text(
                              pkg.location,
                              style: const TextStyle(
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
                                    text: '\$${pkg.price.toInt()}',
                                    style: const TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '/${pkg.priceUnit}',
                                    style: const TextStyle(
                                      color: AppColors.secondaryGrey,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ==================================================
                        // AVATARS + RATING + AVAILABILITY
                        // ==================================================

                        Row(
                          children: [
                            SizedBox(
                              width: 80,
                              height: 28,
                              child: Stack(
                                children: [
                                  _avatar(
                                    'assets/images/hotel_1.jpeg',
                                    0,
                                  ),
                                  _avatar(
                                    'assets/images/hotel_2.jpeg',
                                    16,
                                  ),
                                  _avatar(
                                    'assets/images/popular_package.jpeg',
                                    32,
                                  ),
                                  Positioned(
                                    left: 48,
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: AppColors.orangeAccent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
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
                              pkg.rating.toString(),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface,
                              ),
                            ),

                            const Spacer(),

                            SizedBox(
                              height: 38,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CheckAvailabilityScreen(
                                            package: pkg,
                                          ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  AppColors.primaryBlue,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Check Availability',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 35),

                        // ==================================================
                        // ABOUT TRIP
                        // ==================================================

                        Text(
                          'About Trip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          pkg.description,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Color(0xFF7C858A),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // ==================================================
                        // WHAT'S INCLUDED
                        // ==================================================

                        Text(
                          "What's Included?",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            _includedItem(
                              context: context,
                              icon: Icons.flight,
                              text: 'Flight',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const FlightDetailsScreen(),
                                  ),
                                );
                              },
                            ),

                            _includedItem(
                              context: context,
                              icon:
                              Icons.directions_car_outlined,
                              text: 'Transfer',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const TransportDetailsScreen(),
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
                                    builder: (context) =>
                                        HotelDetailsScreen(
                                          hotel: PackageModel(
                                            id: 'mock_hotel',
                                            title:
                                            'The Enchanted Garden',
                                            image:
                                            'assets/images/hotel_3.jpeg',
                                            location:
                                            'Venezia, Veneto, Italia',
                                            price: 100,
                                            rating: 4.6,
                                            category: 'hotel',
                                            description:
                                            'A beautiful hotel in the heart of Venice.',
                                            gallery: [
                                              'assets/images/hotel_4.jpeg',
                                              'assets/images/hotel_5.jpeg',
                                              'assets/images/hotel_6.jpeg',
                                              'assets/images/hotel_7.jpeg',
                                            ],
                                          ),
                                        ),
                                  ),
                                );
                              },
                            ),

                            _includedItem(
                              context: context,
                              icon:
                              Icons.restaurant_outlined,
                              text: 'Food',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const FoodDetailsScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // ==================================================
                        // IMAGES AND VIDEOS
                        // ==================================================

                        Text(
                          'Image and Videos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface,
                          ),
                        ),

                        const SizedBox(height: 15),

                        _galleryLayout(pkg.gallery),

                        const SizedBox(height: 25),

                        // ==================================================
                        // STANDARD STATE ONLY
                        // ==================================================

                        if (!widget.isBookingState) ...[
                          Center(
                            child: Container(
                              width: double.infinity,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness ==
                                    Brightness.dark
                                    ? const Color(0xFF2C2C2C)
                                    : const Color(0xFFF3FAFF),
                                borderRadius:
                                BorderRadius.circular(24),
                              ),
                              child: TextButton(
                                onPressed: () {},
                                child: Text(
                                  'See all ${pkg.gallery.length} Photos',
                                  style: const TextStyle(
                                    color:
                                    AppColors.primaryBlue,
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
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface,
                            ),
                          ),

                          const SizedBox(height: 15),

                          _buildMap(pkg),

                          const SizedBox(height: 40),
                        ],

                        // ==================================================
                        // BOOK NOW
                        // ==================================================

                        PrimaryButton(
                          text: 'Book Now',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CheckAvailabilityScreen(
                                      package: pkg,
                                    ),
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

          // ==========================================================
          // BACK BUTTON
          // ==========================================================

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: _circleButton(
              icon: Icons.arrow_back,
              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // BOOKMARK BUTTON
  // ================================================================

  Widget _bookmarkButton(BuildContext context) {
    return GestureDetector(
      onTap: _toggleBookmark,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).dividerColor,
            width: 1.5,
          ),
        ),
        child: _isSaving
            ? const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : Icon(
          _isSaved
              ? Icons.bookmark
              : Icons.bookmark_border,
          size: 18,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  // ================================================================
  // DUMMY MAP
  // ================================================================

  Widget _buildMap(PackageModel pkg) {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/images/map.jpeg'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.primaryBlue.withValues(
                alpha: 0.05,
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on,
                  color: Color(0xFFFF685B),
                  size: 48,
                ),

                const SizedBox(height: 4),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: 0.15,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    pkg.location,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkHeading,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 12,
            right: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.my_location,
                    color: Colors.white,
                    size: 10,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${pkg.latitude?.toStringAsFixed(4) ?? "0.0000"}, '
                        '${pkg.longitude?.toStringAsFixed(4) ?? "0.0000"}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 12,
            left: 15,
            child: Row(
              children: [
                Text(
                  'Google',
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.4),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.info_outline,
                  size: 10,
                  color: Colors.black.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // IMAGE
  // ================================================================

  Widget _buildImage(
      String path, {
        double? width,
        double? height,
      }) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) =>
            _imageError(width, height),
      );
    } else {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) =>
            _imageError(width, height),
      );
    }
  }

  Widget _imageError(
      double? width,
      double? height,
      ) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Icon(
        Icons.broken_image,
        color: Colors.grey,
      ),
    );
  }

  // ================================================================
  // CIRCLE BUTTON
  // ================================================================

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
          color: AppColors.darkHeading,
        ),
      ),
    );
  }

  // ================================================================
  // AVATAR
  // ================================================================

  Widget _avatar(
      String asset,
      double left,
      ) {
    return Positioned(
      left: left,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
          image: DecorationImage(
            image: AssetImage(asset),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // ================================================================
  // INCLUDED ITEM
  // ================================================================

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
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness ==
                  Brightness.dark
                  ? const Color(0xFF2C2C2C)
                  : const Color(0xFFF3FAFF),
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

  // ================================================================
  // GALLERY
  // ================================================================

  Widget _galleryLayout(
      List<String> gallery,
      ) {
    if (gallery.isEmpty) {
      return const SizedBox(
        height: 140,
        child: Center(
          child: Text(
            'No gallery images available',
          ),
        ),
      );
    }

    return SizedBox(
      height: 140,
      child: Row(
        children: [
          // --------------------------------------------------------
          // LARGE IMAGE
          // --------------------------------------------------------

          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(gallery[0]),

                  Container(
                    color: Colors.black.withValues(
                      alpha: 0.15,
                    ),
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

          // --------------------------------------------------------
          // RIGHT SIDE IMAGES
          // --------------------------------------------------------

          if (gallery.length > 1)
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius:
                      BorderRadius.circular(15),
                      child: _buildImage(
                        gallery[1],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (gallery.length > 2)
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius:
                              BorderRadius.circular(10),
                              child: _buildImage(
                                gallery[2],
                              ),
                            ),
                          ),

                          if (gallery.length > 3) ...[
                            const SizedBox(width: 10),

                            Expanded(
                              child: ClipRRect(
                                borderRadius:
                                BorderRadius.circular(10),
                                child: _buildImage(
                                  gallery[3],
                                ),
                              ),
                            ),
                          ],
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