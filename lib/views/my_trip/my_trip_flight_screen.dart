import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';
import 'package:travel_app/views/saved/saved_screen.dart';
import 'my_trip_packages_screen.dart';
import 'my_trip_hotel_screen.dart';
import 'trip_boarding_pass_screen.dart';

class MyTripFlightScreen extends StatefulWidget {
  const MyTripFlightScreen({super.key});

  @override
  State<MyTripFlightScreen> createState() => _MyTripFlightScreenState();
}

class _MyTripFlightScreenState extends State<MyTripFlightScreen> {
  final int _selectedCategoryIndex = 1;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _flights = [];

  @override
  void initState() {
    super.initState();
    _loadBookedFlights();
  }

  // ============================================================
  // LOAD USER'S BOOKED FLIGHTS
  // ============================================================

  Future<void> _loadBookedFlights() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = _auth.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          _flights = [];
          _isLoading = false;
          _errorMessage =
          'Please login to view your booked flights.';
        });

        return;
      }

      final snapshot = await _firestore
          .collection('bookings')
          .where(
        'userId',
        isEqualTo: user.uid,
      )
          .where(
        'bookingType',
        isEqualTo: 'flight',
      )
          .get();

      final List<Map<String, dynamic>> flights = [];

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final bookingStatus =
        (data['bookingStatus'] ?? 'confirmed')
            .toString()
            .toLowerCase();

        // Don't show cancelled flights
        if (bookingStatus == 'cancelled') {
          continue;
        }

        flights.add({
          'id': doc.id,

          // Route
          'fromCode':
          data['fromCode'] ?? '',
          'fromCity':
          data['fromCity'] ?? '',

          'toCode':
          data['toCode'] ?? '',
          'toCity':
          data['toCity'] ?? '',

          // Times
          'departureTime':
          data['departureTime'] ?? '',
          'arrivalTime':
          data['arrivalTime'] ?? '',

          // Airline
          'airlineName':
          data['airlineName'] ??
              data['packageTitle'] ??
              '',

          'airlineLogo':
          data['airlineLogo'] ??
              data['packageImage'] ??
              '',

          // Flight information
          'flightClass':
          data['flightClass'] ?? 'Economy',

          'flightNo':
          data['flightNo'] ?? 'RD8CV',

          'gate':
          data['gate'] ?? 'B2',

          // Seat
          'seat':
          data['seat'] ?? '',

          // Price
          'price':
          data['price'] ?? 0,

          'totalAmount':
          data['totalAmount'] ?? 0,

          // Booking status
          'bookingStatus':
          data['bookingStatus'] ??
              'confirmed',

          'paymentStatus':
          data['paymentStatus'] ??
              'paid',

          // Dates
          'startDate':
          data['startDate'],

          'endDate':
          data['endDate'],
        });
      }

      // Newest booking first
      flights.sort((a, b) {
        final aDate = a['startDate'];
        final bDate = b['startDate'];

        if (aDate is Timestamp &&
            bDate is Timestamp) {
          return bDate.compareTo(aDate);
        }

        return 0;
      });

      if (!mounted) return;

      setState(() {
        _flights = flights;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
        'Unable to load booked flights.';
      });

      debugPrint(
        'Load flights error: $e',
      );
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar:
      _bottomNavigation(),
      body: SafeArea(
        child: Column(
          children: [
            // ==================================================
            // HEADER
            // ==================================================

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 15,
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage:
                    AssetImage(
                      'assets/images/popular_package.jpeg',
                    ),
                  ),

                  Text(
                    'MyTrip',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.w700,
                      color:
                      Theme.of(context)
                          .colorScheme
                          .onSurface,
                    ),
                  ),

                  Container(
                    width: 40,
                    height: 40,
                    decoration:
                    BoxDecoration(
                      color:
                      Theme.of(context)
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
                ],
              ),
            ),

            // ==================================================
            // CATEGORY TABS
            // ==================================================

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

            // ==================================================
            // RESULT COUNT
            // ==================================================

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              child: Align(
                alignment:
                Alignment.centerLeft,
                child: Text(
                  'Result found (${_flights.length.toString().padLeft(2, '0')})',
                  style:
                  const TextStyle(
                    fontSize: 14,
                    fontWeight:
                    FontWeight.w500,
                    color:
                    AppColors.secondaryGrey,
                  ),
                ),
              ),
            ),

            // ==================================================
            // FLIGHTS
            // ==================================================

            Expanded(
              child:
              _buildFlightContent(),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // FLIGHT CONTENT
  // ============================================================

  Widget _buildFlightContent() {
    if (_isLoading) {
      return const Center(
        child:
        CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding:
          const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.grey,
              ),

              const SizedBox(height: 15),

              Text(
                _errorMessage!,
                textAlign:
                TextAlign.center,
                style:
                const TextStyle(
                  color:
                  AppColors.secondaryGrey,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed:
                _loadBookedFlights,
                child:
                const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_flights.isEmpty) {
      return RefreshIndicator(
        onRefresh:
        _loadBookedFlights,
        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 130),

            Icon(
              Icons.flight_outlined,
              size: 60,
              color: Colors.grey,
            ),

            SizedBox(height: 20),

            Center(
              child: Text(
                'No booked flights yet.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ),

            SizedBox(height: 8),

            Center(
              child: Text(
                'Your booked flights will appear here.',
                style: TextStyle(
                  fontSize: 13,
                  color:
                  AppColors.secondaryGrey,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh:
      _loadBookedFlights,
      child: ListView.builder(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 24,
        ),
        physics:
        const AlwaysScrollableScrollPhysics(),
        itemCount:
        _flights.length,
        itemBuilder:
            (context, index) {
          final flight =
          _flights[index];

          return Padding(
            padding:
            const EdgeInsets.only(
              bottom: 16,
            ),
            child:
            FlightTicketCard(
              fromCode:
              flight['fromCode']
                  .toString(),

              fromCity:
              flight['fromCity']
                  .toString(),

              toCode:
              flight['toCode']
                  .toString(),

              toCity:
              flight['toCity']
                  .toString(),

              duration:
              _calculateDuration(
                flight['departureTime']
                    ?.toString(),
                flight['arrivalTime']
                    ?.toString(),
              ),

              departureTime:
              flight['departureTime']
                  .toString(),

              arrivalTime:
              flight['arrivalTime']
                  .toString(),

              date:
              _formatDate(
                flight['startDate'],
              ),

              airlineName:
              flight['airlineName']
                  .toString(),

              price:
              _formatPrice(
                flight['price'],
              ),

              cutoutColor:
              Theme.of(context)
                  .scaffoldBackgroundColor,

              onTap: () {
                _openBoardingPass(
                  flight,
                );
              },
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // OPEN BOARDING PASS
  // ============================================================

  void _openBoardingPass(
      Map<String, dynamic> flight,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            TripBoardingPassScreen(
              bookingId:
              flight['id']
                  .toString(),
              flightData:
              flight,
            ),
      ),
    ).then((_) {
      // Reload after returning.
      _loadBookedFlights();
    });
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _formatDate(
      dynamic value,
      ) {
    if (value is Timestamp) {
      final date =
      value.toDate();

      return '${_monthName(date.month)} '
          '${date.day}, '
          '${date.year}';
    }

    return 'Date unavailable';
  }

  String _monthName(
      int month,
      ) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month];
  }

  // ============================================================
  // PRICE
  // ============================================================

  String _formatPrice(
      dynamic value,
      ) {
    if (value == null) {
      return '0';
    }

    if (value is num) {
      return value
          .toStringAsFixed(0);
    }

    return value.toString();
  }

  // ============================================================
  // DURATION
  // ============================================================

  String _calculateDuration(
      String? departure,
      String? arrival,
      ) {
    if (departure == null ||
        arrival == null ||
        departure.isEmpty ||
        arrival.isEmpty) {
      return '--';
    }

    try {
      final dep =
      _parseTime(departure);

      final arr =
      _parseTime(arrival);

      var difference =
      arr.difference(dep);

      // Arrival can be next day.
      if (difference.isNegative) {
        difference +=
        const Duration(
          days: 1,
        );
      }

      final hours =
          difference.inHours;

      final minutes =
          difference.inMinutes % 60;

      return '${hours.toString().padLeft(2, '0')}h '
          '${minutes.toString().padLeft(2, '0')}m';
    } catch (_) {
      return '--';
    }
  }

  DateTime _parseTime(
      String time,
      ) {
    final parts =
    time.split(':');

    return DateTime(
      2000,
      1,
      1,
      int.parse(parts[0]),
      int.parse(parts[1]),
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
    final isSelected =
        _selectedCategoryIndex ==
            index;

    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const MyTripPackagesScreen(),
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
            padding:
            const EdgeInsets.all(14),
            decoration:
            BoxDecoration(
              color: isSelected
                  ? const Color(
                0xFFEAF7FF,
              )
                  : Theme.of(context)
                  .colorScheme
                  .surface,
              borderRadius:
              BorderRadius.circular(
                16,
              ),
              border:
              Border.all(
                color: isSelected
                    ? AppColors
                    .primaryBlue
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
              fontWeight:
              isSelected
                  ? FontWeight.w600
                  : FontWeight.w400,
              color:
              isSelected
                  ? AppColors
                  .primaryBlue
                  : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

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
          border:
          Border(
            top: BorderSide(
              color:
              Theme.of(context)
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
                  if (index == 0) {
                    Navigator.popUntil(
                      context,
                          (route) =>
                      route.isFirst,
                    );
                  } else if (index == 2) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                        const SavedScreen(),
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
                        color:
                        selected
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
                        style:
                        TextStyle(
                          fontSize: 9,
                          color:
                          selected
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