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

  final List<Map<String, String>> _flights = [
    {
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 30m',
      'departureTime': '19:00',
      'arrivalTime': '01:30',
      'departureDate': 'June 07, 2023',
      'arrivalDate': 'June 08, 2023',
      'airlineName': 'American Airlines',
      'price': '160',
    },
    {
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '07h 00m',
      'departureTime': '19:00',
      'arrivalTime': '02:00',
      'departureDate': 'June 07, 2023',
      'arrivalDate': 'June 08, 2023',
      'airlineName': 'Lufthansa Airlines',
      'price': '150',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _bottomNavigation(),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage('assets/images/popular_package.jpeg'),
                  ),
                  Text(
                    'MyTrip',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.grid_view_rounded, size: 20),
                  ),
                ],
              ),
            ),

            // Category Tabs
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildCategoryTab(0, 'Packages', 'assets/icons/package.png'),
                  _buildCategoryTab(1, 'Flight', 'assets/icons/flight.png'),
                  _buildCategoryTab(2, 'Hotel', 'assets/icons/hotel.png'),
                ],
              ),
            ),

            // Result Count
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Result found (02)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryGrey,
                  ),
                ),
              ),
            ),

            // Flights List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _flights.length,
                itemBuilder: (context, index) {
                  final flight = _flights[index];
                  return FlightTicketCard(
                    fromCode: flight['fromCode']!,
                    fromCity: flight['fromCity']!,
                    toCode: flight['toCode']!,
                    toCity: flight['toCity']!,
                    duration: flight['duration']!,
                    departureTime: flight['departureTime']!,
                    arrivalTime: flight['arrivalTime']!,
                    date: flight['departureDate']!,
                    arrivalDate: flight['arrivalDate'],
                    airlineName: flight['airlineName']!,
                    price: flight['price']!,
                    cutoutColor: Theme.of(context).scaffoldBackgroundColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TripBoardingPassScreen(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab(int index, String label, String iconPath) {
    bool isSelected = _selectedCategoryIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MyTripPackagesScreen()),
          );
        } else if (index == 2) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MyTripHotelScreen()),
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
              color: isSelected ? const Color(0xFFEAF7FF) : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.primaryBlue : Theme.of(context).dividerColor,
              ),
            ),
            child: Image.asset(iconPath),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? AppColors.primaryBlue : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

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
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerColor,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final selected = index == 1; // My Trip selected

            return GestureDetector(
              onTap: () {
                if (index == 0) {
                  Navigator.popUntil(context, (route) => route.isFirst);
                } else if (index == 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const SavedScreen()),
                  );
                }
              },
              child: SizedBox(
                width: 65,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      items[index][0] as IconData,
                      size: 21,
                      color: selected ? AppColors.primaryBlue : Colors.grey,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items[index][1] as String,
                      style: TextStyle(
                        fontSize: 9,
                        color: selected ? AppColors.primaryBlue : Colors.grey,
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
