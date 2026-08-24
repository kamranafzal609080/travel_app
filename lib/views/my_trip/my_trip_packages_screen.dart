import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/booking_model.dart';
import 'package:travel_app/services/booking_service.dart';
import 'package:travel_app/views/saved/saved_screen.dart';
import 'package:travel_app/views/settings/settings_screen.dart';
import '../profile/hamburger_menu_screen.dart';
import 'package_trip_details_screen.dart';
import 'my_trip_flight_screen.dart';
import 'my_trip_hotel_screen.dart';

class MyTripPackagesScreen extends StatefulWidget {
  const MyTripPackagesScreen({super.key});

  @override
  State<MyTripPackagesScreen> createState() =>
      _MyTripPackagesScreenState();
}

class _MyTripPackagesScreenState
    extends State<MyTripPackagesScreen> {
  final int _selectedCategoryIndex = 0;
  final BookingService _bookingService = BookingService();

  List<BookingModel> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      if (mounted) {
        setState(() {
          _bookings = [];
          _isLoading = false;
        });
      }
      return;
    }

    try {
      // Get all bookings of current user
      final allBookings = await _bookingService
          .getUserBookings(currentUser.uid);

      // IMPORTANT:
      // Packages tab mein sirf package bookings show hongi.
      // Flight aur hotel bookings yahan show nahi hongi.
      final bookings = allBookings
          .where(
            (booking) =>
        booking.bookingType.toLowerCase() == 'package',
      )
          .toList();

      // Sort locally instead of using Firestore orderBy().
      bookings.sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;

        if (aDate == null && bDate == null) {
          return 0;
        }

        if (aDate == null) {
          return 1;
        }

        if (bDate == null) {
          return -1;
        }

        return bDate.compareTo(aDate);
      });

      if (!mounted) return;

      setState(() {
        _bookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _bookings = [];
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to load trips: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _bottomNavigation(),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 15,
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage(
                      'assets/images/popular_package.jpeg',
                    ),
                  ),

                  Text(
                    'MyTrip',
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
                        borderRadius:
                        BorderRadius.circular(12),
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

            // Category Tabs
            Padding(
              padding:
              const EdgeInsets.symmetric(
                vertical: 20,
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
                children: [
                  _buildCategoryTab(
                    0,
                    'Packages',
                    'assets/icons/package.png',
                  ),
                  _buildCategoryTab(
                    1,
                    'Flight',
                    'assets/icons/flight.png',
                  ),
                  _buildCategoryTab(
                    2,
                    'Hotel',
                    'assets/icons/hotel.png',
                  ),
                ],
              ),
            ),

            // Result Count
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Result found (${_bookings.length.toString().padLeft(2, '0')})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryGrey,
                  ),
                ),
              ),
            ),

            // Packages List
            Expanded(
              child: _isLoading
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : _bookings.isEmpty
                  ? RefreshIndicator(
                onRefresh: _loadBookings,
                child: ListView(
                  physics:
                  const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(
                      height: 250,
                      child: Center(
                        child: Text(
                          'No package trips booked yet.',
                        ),
                      ),
                    ),
                  ],
                ),
              )
                  : RefreshIndicator(
                onRefresh: _loadBookings,
                child: ListView.builder(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                  itemCount: _bookings.length,
                  itemBuilder:
                      (context, index) {
                    final booking =
                    _bookings[index];

                    return _buildPackageCard(
                      booking,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PackageTripDetailsScreen(
                                  packageData: {
                                    'id': booking.id,
                                    'packageId':
                                    booking.packageId,
                                    'packageTitle':
                                    booking.packageTitle,
                                    'packageImage':
                                    booking.packageImage,
                                    'location':
                                    booking.location,
                                    'bookingType':
                                    booking.bookingType,
                                    'paymentMethod':
                                    booking.paymentMethod,
                                    'duration':
                                    booking.duration,
                                    'startDate':
                                    booking.startDate,
                                    'endDate':
                                    booking.endDate,
                                    'guests':
                                    booking.guests,
                                    'price':
                                    booking.price,
                                    'totalAmount':
                                    booking.totalAmount,
                                    'bookingStatus':
                                    booking.bookingStatus,
                                    'paymentStatus':
                                    booking.paymentStatus,
                                    'seat':
                                    booking.seat,
                                    'createdAt':
                                    booking.createdAt,
                                    'updatedAt':
                                    booking.updatedAt,
                                  },
                                ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CATEGORY TAB
  // ============================================================

  Widget _buildCategoryTab(
      int index,
      String label,
      String iconPath,
      ) {
    final bool isSelected =
        _selectedCategoryIndex == index;

    return GestureDetector(
      onTap: () {
        if (index == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const MyTripFlightScreen(),
            ),
          );
        } else if (index == 2) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const MyTripHotelScreen(),
            ),
          );
        }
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
              borderRadius:
              BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryBlue
                    : Theme.of(context)
                    .dividerColor,
              ),
            ),
            child: Image.asset(iconPath),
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

  // ============================================================
  // PACKAGE CARD
  // ============================================================

  Widget _buildPackageCard(
      BookingModel booking,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        margin:
        const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius:
          BorderRadius.circular(22),
        ),
        child: ClipRRect(
          borderRadius:
          BorderRadius.circular(22),
          child: Stack(
            children: [
              // Image
              Positioned.fill(
                child: booking.packageImage
                    .startsWith('assets/')
                    ? Image.asset(
                  booking.packageImage,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) {
                    return Container(
                      color:
                      Colors.grey.shade300,
                    );
                  },
                )
                    : Image.network(
                  booking.packageImage,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) {
                    return Container(
                      color:
                      Colors.grey.shade300,
                    );
                  },
                ),
              ),

              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin:
                    Alignment.topCenter,
                    end:
                    Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(
                        alpha: 0.7,
                      ),
                    ],
                  ),
                ),
              ),

              // Status
              Positioned(
                top: 15,
                left: 15,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: booking.bookingStatus
                        .toLowerCase() ==
                        'cancelled'
                        ? Colors.grey
                        : AppColors.successGreen,
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                  child: Text(
                    booking.bookingStatus
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight:
                      FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Bottom Info
              Positioned(
                bottom: 15,
                left: 15,
                right: 15,
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.packageTitle,
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${booking.location} • ${booking.guests} Guests',
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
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

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  Widget _bottomNavigation() {
    final items = [
      [Icons.home_outlined, 'Home'],
      [Icons.luggage_outlined, 'My Trip'],
      [Icons.bookmark_border, 'Saved'],
      [Icons.settings_outlined, 'Settings'],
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
              color: Theme.of(context)
                  .dividerColor,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment:
          MainAxisAlignment.spaceAround,
          children:
          List.generate(items.length, (index) {
            final selected = index == 1;

            return GestureDetector(
              onTap: () {
                if (index == 0) {
                  Navigator.popUntil(
                    context,
                        (route) => route.isFirst,
                  );
                } else if (index == 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const SavedScreen(),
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
                      items[index][0]
                      as IconData,
                      size: 21,
                      color: selected
                          ? AppColors.primaryBlue
                          : Colors.grey,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      items[index][1]
                      as String,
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
          }),
        ),
      ),
    );
  }
}