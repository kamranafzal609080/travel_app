import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/hotel_card.dart';
import 'package:travel_app/views/saved/saved_screen.dart';
import 'package:travel_app/views/settings/settings_screen.dart';
import '../profile/hamburger_menu_screen.dart';

import 'my_trip_packages_screen.dart';
import 'my_trip_flight_screen.dart';
import 'trip_hotel_details_screen.dart';

class MyTripHotelScreen extends StatefulWidget {
  const MyTripHotelScreen({super.key});

  @override
  State<MyTripHotelScreen> createState() =>
      _MyTripHotelScreenState();
}

class _MyTripHotelScreenState
    extends State<MyTripHotelScreen> {
  final int _selectedCategoryIndex = 2;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  Future<List<Map<String, dynamic>>>
  _loadHotelBookings() async {
    final user = _auth.currentUser;

    if (user == null) {
      return [];
    }

    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where(
        'userId',
        isEqualTo: user.uid,
      )
          .get();

      final hotels = <Map<String, dynamic>>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();

        // ==========================================================
        // ONLY HOTEL BOOKINGS
        // ==========================================================

        final bookingType =
        (data['bookingType'] ?? '')
            .toString()
            .toLowerCase()
            .trim();

        if (bookingType != 'hotel') {
          continue;
        }

        // ==========================================================
        // HIDE CANCELLED HOTELS
        // ==========================================================

        final bookingStatus =
        (data['bookingStatus'] ??
            data['status'] ??
            'confirmed')
            .toString()
            .toLowerCase()
            .trim();

        if (bookingStatus == 'cancelled') {
          continue;
        }

        // ==========================================================
        // HOTEL DATA
        // ==========================================================

        final hotelName =
            data['hotelName'] ??
                data['packageTitle'] ??
                'Hotel';

        final hotelImage =
            data['hotelImage'] ??
                data['packageImage'] ??
                'assets/images/popular_package.jpeg';

        final location =
            data['location'] ??
                data['destination'] ??
                'Location unavailable';

        final rating =
        (data['rating'] ?? '4.8')
            .toString();

        final price = _formatPrice(
          data['price'] ??
              data['totalAmount'] ??
              0,
        );

        hotels.add({
          ...data,

          // Firestore document ID
          'id': doc.id,

          // Normalized values for UI
          'bookingStatus': bookingStatus,
          'bookingType': bookingType,
          'hotelName': hotelName.toString(),
          'image': hotelImage.toString(),
          'location': location.toString(),
          'rating': rating,
          'price': price,
        });
      }

      // ==========================================================
      // SORT NEWEST FIRST
      // ==========================================================

      hotels.sort((a, b) {
        final aCreated =
        a['createdAt'];

        final bCreated =
        b['createdAt'];

        if (aCreated is Timestamp &&
            bCreated is Timestamp) {
          return bCreated.compareTo(aCreated);
        }

        return 0;
      });

      return hotels;
    } catch (e) {
      debugPrint(
        'Error loading hotel bookings: $e',
      );

      rethrow;
    }
  }

  // ================================================================
  // FORMAT PRICE
  // ================================================================

  String _formatPrice(dynamic value) {
    if (value is num) {
      return value.toStringAsFixed(0);
    }

    final parsed =
    double.tryParse(
      value.toString(),
    );

    if (parsed != null) {
      return parsed.toStringAsFixed(0);
    }

    return '0';
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context)
          .scaffoldBackgroundColor,

      bottomNavigationBar:
      _bottomNavigation(),

      body: SafeArea(
        child: Column(
          children: [

            // ========================================================
            // HEADER
            // ========================================================

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 15,
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
                children: [

                  const CircleAvatar(
                    radius: 22,
                    backgroundImage:
                    AssetImage(
                      'assets/images/'
                          'popular_package.jpeg',
                    ),
                    backgroundColor:
                    Color(0xFFF3FAFF),
                  ),

                  Text(
                    'MyTrip',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.w700,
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
                      decoration:
                      BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surface,
                        borderRadius:
                        BorderRadius.circular(
                          12,
                        ),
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

            // ========================================================
            // CATEGORY TABS
            // ========================================================

            Padding(
              padding:
              const EdgeInsets.symmetric(
                vertical: 20,
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .spaceEvenly,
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

            // ========================================================
            // HOTEL BOOKINGS
            // ========================================================

            Expanded(
              child:
              FutureBuilder<
                  List<
                      Map<String,
                          dynamic>>>(
                future:
                _loadHotelBookings(),

                builder:
                    (context, snapshot) {

                  // --------------------------------------------------
                  // LOADING
                  // --------------------------------------------------

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  }

                  // --------------------------------------------------
                  // ERROR
                  // --------------------------------------------------

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding:
                        const EdgeInsets.all(
                          24,
                        ),
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                          children: [

                            const Icon(
                              Icons.error_outline,
                              size: 50,
                              color: Colors.grey,
                            ),

                            const SizedBox(
                              height: 15,
                            ),

                            const Text(
                              'Unable to load hotel bookings.',
                              textAlign:
                              TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(
                              height: 15,
                            ),

                            ElevatedButton(
                              onPressed: () {
                                setState(() {});
                              },
                              child:
                              const Text(
                                'Retry',
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final hotels =
                      snapshot.data ?? [];

                  return Column(
                    children: [

                      // ------------------------------------------------
                      // RESULT COUNT
                      // ------------------------------------------------

                      Padding(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                        child: Align(
                          alignment:
                          Alignment.centerLeft,
                          child: Text(
                            'Result found '
                                '(${hotels.length.toString().padLeft(2, '0')})',
                            style:
                            const TextStyle(
                              fontSize: 14,
                              fontWeight:
                              FontWeight.w500,
                              color: AppColors
                                  .secondaryGrey,
                            ),
                          ),
                        ),
                      ),

                      // ------------------------------------------------
                      // EMPTY
                      // ------------------------------------------------

                      if (hotels.isEmpty)
                        const Expanded(
                          child: Center(
                            child: Text(
                              'No hotel bookings yet.',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        )

                      // ------------------------------------------------
                      // HOTEL LIST
                      // ------------------------------------------------

                      else
                        Expanded(
                          child:
                          RefreshIndicator(
                            onRefresh: () async {
                              setState(() {});
                              await Future.delayed(
                                const Duration(
                                  milliseconds: 300,
                                ),
                              );
                            },

                            child:
                            ListView.builder(
                              physics:
                              const AlwaysScrollableScrollPhysics(),

                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal: 24,
                              ),

                              itemCount:
                              hotels.length,

                              itemBuilder:
                                  (context, index) {

                                final hotel =
                                hotels[index];

                                return Padding(
                                  padding:
                                  const EdgeInsets
                                      .only(
                                    bottom: 16,
                                  ),

                                  child:
                                  HotelCard(
                                    image:
                                    hotel['image']
                                    as String,

                                    hotelName:
                                    hotel['hotelName']
                                    as String,

                                    price:
                                    hotel['price']
                                    as String,

                                    rating:
                                    hotel['rating']
                                    as String,

                                    onTap: () async {

                                      final result =
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                              TripHotelDetailsScreen(
                                                hotelData:
                                                hotel,
                                              ),
                                        ),
                                      );

                                      // =================================================
                                      // REFRESH AFTER CANCEL
                                      // =================================================

                                      if (result == true &&
                                          mounted) {
                                        setState(() {});
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // CATEGORY TAB
  // ================================================================

  Widget _buildCategoryTab(
      int index,
      String label,
      String iconPath,
      ) {
    final bool isSelected =
        _selectedCategoryIndex ==
            index;

    return GestureDetector(
      onTap: () {

        // Packages
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const MyTripPackagesScreen(),
            ),
          );
        }

        // Flight
        else if (index == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const MyTripFlightScreen(),
            ),
          );
        }
      },

      child: Column(
        children: [

          Container(
            width: 60,
            height: 60,
            padding:
            const EdgeInsets.all(14),

            decoration:
            BoxDecoration(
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

            child:
            Image.asset(iconPath),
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

  // ================================================================
  // BOTTOM NAVIGATION
  // ================================================================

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

        decoration:
        BoxDecoration(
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
          MainAxisAlignment
              .spaceAround,

          children:
          List.generate(
            items.length,
                (index) {

              final selected =
                  index == 1;

              return GestureDetector(
                onTap: () {

                  // Home
                  if (index == 0) {
                    Navigator.popUntil(
                      context,
                          (route) =>
                      route.isFirst,
                    );
                  }

                  // Saved
                  else if (index == 2) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const SavedScreen(),
                      ),
                    );
                  }

                  // Settings
                  else if (index == 3) {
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
                    MainAxisAlignment
                        .center,

                    children: [

                      Icon(
                        items[index][0]
                        as IconData,
                        size: 21,
                        color: selected
                            ? AppColors
                            .primaryBlue
                            : Colors.grey,
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        items[index][1]
                        as String,
                        style: TextStyle(
                          fontSize: 9,
                          color: selected
                              ? AppColors
                              .primaryBlue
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