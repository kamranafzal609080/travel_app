import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/views/my_trip/my_trip_packages_screen.dart';
import 'package:travel_app/views/settings/settings_screen.dart';

import '../profile/hamburger_menu_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _selectedCategoryIndex = 0;

  // ============================================================
  // SAVED PACKAGES STREAM
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> _savedPackagesStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('saved')
        .where('userId', isEqualTo: user.uid)
        .where('itemType', isEqualTo: 'package')
        .snapshots();
  }

  // ============================================================
  // SAVED HOTELS STREAM
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> _savedHotelsStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('saved')
        .where('userId', isEqualTo: user.uid)
        .where('itemType', isEqualTo: 'hotel')
        .snapshots();
  }

  // ============================================================
  // SAVED PLACES STREAM
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> _savedPlacesStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('saved')
        .where('userId', isEqualTo: user.uid)
        .where('itemType', isEqualTo: 'place')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _bottomNavigation(),
      body: SafeArea(
        child: Column(
          children: [
            // ======================================================
            // HEADER
            // ======================================================

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 15,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage(
                      'assets/images/popular_package.jpeg',
                    ),
                    backgroundColor: Color(0xFFF3FAFF),
                  ),

                  Text(
                    'Saved',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const HamburgerMenuScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.grid_view_rounded,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ======================================================
            // CATEGORY TABS
            // ======================================================

            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 20,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                ),
                child: Row(
                  children: [
                    _buildCategoryTab(
                      0,
                      'Packages',
                      'assets/icons/package.png',
                    ),

                    const SizedBox(width: 20),

                    _buildCategoryTab(
                      1,
                      'Flight',
                      'assets/icons/flight.png',
                    ),

                    const SizedBox(width: 20),

                    _buildCategoryTab(
                      2,
                      'Places',
                      'assets/icons/places.png',
                    ),

                    const SizedBox(width: 20),

                    _buildCategoryTab(
                      3,
                      'Hotel',
                      'assets/icons/hotel.png',
                    ),
                  ],
                ),
              ),
            ),

            // ======================================================
            // SELECTED CATEGORY CONTENT
            // ======================================================

            Expanded(
              child: _buildSelectedCategory(),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // CATEGORY CONTENT
  // ==============================================================

  Widget _buildSelectedCategory() {
    // Packages
    if (_selectedCategoryIndex == 0) {
      return _buildSavedPackages();
    }

    // Places
    if (_selectedCategoryIndex == 2) {
      return _buildSavedPlaces();
    }

    // Hotels
    if (_selectedCategoryIndex == 3) {
      return _buildSavedHotels();
    }

    // Flight intentionally skipped
    return const Center(
      child: Text(
        'No saved items yet.',
        style: TextStyle(
          fontSize: 14,
          color: AppColors.secondaryGrey,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ==============================================================
  // SAVED PACKAGES
  // ==============================================================

  Widget _buildSavedPackages() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text(
          'Please login to view saved packages.',
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _savedPackagesStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Unable to load saved packages.\n\n'
                    '${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];

        if (documents.isEmpty) {
          return _emptyState(
            icon: Icons.bookmark_border,
            text: 'No saved packages yet.',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resultCount(documents.length),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: documents.length,
                itemBuilder: (context, index) {
                  final data = documents[index].data();

                  return _buildSavedCard(
                    data,
                    documents[index].id,
                    type: 'package',
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ==============================================================
  // SAVED HOTELS
  // ==============================================================

  Widget _buildSavedHotels() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text(
          'Please login to view saved hotels.',
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _savedHotelsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Unable to load saved hotels.\n\n'
                    '${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];

        if (documents.isEmpty) {
          return _emptyState(
            icon: Icons.hotel_outlined,
            text: 'No saved hotels yet.',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resultCount(documents.length),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: documents.length,
                itemBuilder: (context, index) {
                  final data = documents[index].data();

                  return _buildSavedCard(
                    data,
                    documents[index].id,
                    type: 'hotel',
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ==============================================================
  // SAVED PLACES
  // ==============================================================

  Widget _buildSavedPlaces() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text(
          'Please login to view saved places.',
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _savedPlacesStream(),
      builder: (context, snapshot) {
        // ----------------------------------------------------------
        // LOADING
        // ----------------------------------------------------------

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // ----------------------------------------------------------
        // ERROR
        // ----------------------------------------------------------

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Unable to load saved places.\n\n'
                    '${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];

        // ----------------------------------------------------------
        // EMPTY
        // ----------------------------------------------------------

        if (documents.isEmpty) {
          return _emptyState(
            icon: Icons.location_on_outlined,
            text: 'No saved places yet.',
          );
        }

        // ----------------------------------------------------------
        // LIST
        // ----------------------------------------------------------

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resultCount(documents.length),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: documents.length,
                itemBuilder: (context, index) {
                  final data = documents[index].data();

                  return _buildSavedCard(
                    data,
                    documents[index].id,
                    type: 'place',
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ==============================================================
  // RESULT COUNT
  // ==============================================================

  Widget _resultCount(int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 10,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Result found (${count.toString().padLeft(2, '0')})',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.secondaryGrey,
          ),
        ),
      ),
    );
  }

  // ==============================================================
  // EMPTY STATE
  // ==============================================================

  Widget _emptyState({
    required IconData icon,
    required String text,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 55,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // SAVED CARD
  // ==============================================================

  Widget _buildSavedCard(
      Map<String, dynamic> item,
      String documentId, {
        required String type,
      }) {
    final bool isHotel = type == 'hotel';
    final bool isPlace = type == 'place';

    String name;

    if (isHotel) {
      name = item['hotelName']?.toString() ??
          item['title']?.toString() ??
          'Hotel';
    } else if (isPlace) {
      name = item['placeName']?.toString() ??
          item['title']?.toString() ??
          'Place';
    } else {
      name = item['title']?.toString() ??
          'Package';
    }

    final String image =
        item['image']?.toString() ??
            'assets/images/popular_package.jpeg';

    final String rating =
        item['rating']?.toString() ?? '0.0';

    final String location =
        item['location']?.toString() ?? '';

    return Container(
      height: 180,
      margin: const EdgeInsets.only(
        bottom: 20,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // ========================================================
          // IMAGE
          // ========================================================

          Positioned.fill(
            child: _buildItemImage(image),
          ),

          // ========================================================
          // GRADIENT
          // ========================================================

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(
                      alpha: 0.75,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ========================================================
          // RATING
          // ========================================================

          Positioned(
            top: 15,
            left: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: AppColors.orangeAccent,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    rating,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ========================================================
          // LOCATION
          // ========================================================

          Positioned(
            bottom: 43,
            left: 15,
            right: 15,
            child: Row(
              children: [
                const Icon(
                  Icons.location_on,
                  size: 13,
                  color: Colors.white,
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ========================================================
          // NAME
          // ========================================================

          Positioned(
            bottom: 15,
            left: 15,
            right: 65,
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          // ========================================================
          // REMOVE BOOKMARK
          // ========================================================

          Positioned(
            bottom: 15,
            right: 15,
            child: GestureDetector(
              onTap: () {
                if (type == 'package') {
                  _removeSavedPackage(documentId);
                } else if (type == 'hotel') {
                  _removeSavedHotel(documentId);
                } else if (type == 'place') {
                  _removeSavedPlace(documentId);
                }
              },
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bookmark,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // IMAGE
  // ==============================================================

  Widget _buildItemImage(String image) {
    if (image.startsWith('http://') ||
        image.startsWith('https://')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) {
          return _imagePlaceholder();
        },
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (
          context,
          error,
          stackTrace,
          ) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Colors.grey,
          size: 40,
        ),
      ),
    );
  }

  // ==============================================================
  // REMOVE PACKAGE
  // ==============================================================

  Future<void> _removeSavedPackage(
      String documentId,
      ) async {
    try {
      await FirebaseFirestore.instance
          .collection('saved')
          .doc(documentId)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Package removed from Saved.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to remove package: $e',
          ),
        ),
      );
    }
  }

  // ==============================================================
  // REMOVE HOTEL
  // ==============================================================

  Future<void> _removeSavedHotel(
      String documentId,
      ) async {
    try {
      await FirebaseFirestore.instance
          .collection('saved')
          .doc(documentId)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hotel removed from Saved.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to remove hotel: $e',
          ),
        ),
      );
    }
  }

  // ==============================================================
  // REMOVE PLACE
  // ==============================================================

  Future<void> _removeSavedPlace(
      String documentId,
      ) async {
    try {
      await FirebaseFirestore.instance
          .collection('saved')
          .doc(documentId)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Place removed from Saved.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to remove place: $e',
          ),
        ),
      );
    }
  }

  // ==============================================================
  // CATEGORY TAB
  // ==============================================================

  Widget _buildCategoryTab(
      int index,
      String label,
      String iconPath,
      ) {
    final bool isSelected =
        _selectedCategoryIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategoryIndex = index;
        });
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFEAF7FF)
                  : Theme.of(context)
                  .colorScheme
                  .surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryBlue
                    : Theme.of(context).dividerColor,
              ),
            ),
            child: Image.asset(
              iconPath,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected
                  ? FontWeight.w600
                  : FontWeight.w400,
              color: isSelected
                  ? AppColors.primaryBlue
                  : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // BOTTOM NAVIGATION
  // ==============================================================

  Widget _bottomNavigation() {
    final items = [
      [
        Icons.home_outlined,
        'Home',
      ],
      [
        Icons.luggage_outlined,
        'My Trip',
      ],
      [
        Icons.bookmark_border,
        'Saved',
      ],
      [
        Icons.settings_outlined,
        'Settings',
      ],
    ];

    return SafeArea(
      top: false,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Theme.of(context)
              .scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerColor,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment:
          MainAxisAlignment.spaceAround,
          children: List.generate(
            items.length,
                (index) {
              final selected = index == 2;

              return GestureDetector(
                onTap: () {
                  if (index == 0) {
                    Navigator.popUntil(
                      context,
                          (route) => route.isFirst,
                    );
                  } else if (index == 1) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const MyTripPackagesScreen(),
                      ),
                    );
                  } else if (index == 3) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SettingsScreen(),
                      ),
                    );
                  }
                },
                child: SizedBox(
                  width: 65,
                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[index][0] as IconData,
                        size: 21,
                        color: selected
                            ? AppColors.primaryBlue
                            : Colors.grey,
                      ),

                      const SizedBox(height: 4),

                      Text(
                        items[index][1] as String,
                        style: TextStyle(
                          fontSize: 9,
                          color: selected
                              ? AppColors.primaryBlue
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}