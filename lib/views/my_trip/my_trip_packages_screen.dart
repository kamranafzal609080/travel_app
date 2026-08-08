import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package_trip_details_screen.dart';
import 'my_trip_flight_screen.dart';

class MyTripPackagesScreen extends StatefulWidget {
  const MyTripPackagesScreen({super.key});

  @override
  State<MyTripPackagesScreen> createState() => _MyTripPackagesScreenState();
}

class _MyTripPackagesScreenState extends State<MyTripPackagesScreen> {
  final int _selectedCategoryIndex = 0;

  final List<Map<String, dynamic>> _packages = [
    {
      'name': 'Jammu Kashmir',
      'image': 'assets/images/mytrip_1.jpeg',
      'rating': '4.8',
      'subtitle': '2 days 3 night full package',
    },
    {
      'name': 'Rome, Italy',
      'image': 'assets/images/mytrip_2.jpeg',
      'rating': '4.7',
      'subtitle': '2 days 3 night full package',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                  const Text(
                    'MyTrip',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkHeading,
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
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
                  'Result found (04)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryGrey,
                  ),
                ),
              ),
            ),

            // Packages List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _packages.length,
                itemBuilder: (context, index) {
                  final pkg = _packages[index];
                  return _buildPackageCard(pkg, () {
                    if (pkg['name'] == 'Jammu Kashmir') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PackageTripDetailsScreen(
                            packageData: pkg,
                          ),
                        ),
                      );
                    }
                  });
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
        if (index == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MyTripFlightScreen()),
          );
        }
        // index 0 is already selected
        // index 2 (Hotel) will be implemented later
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFEAF7FF) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.primaryBlue : const Color(0xFFF0F0F0),
              ),
            ),
            child: Image.asset(iconPath, color: isSelected ? AppColors.primaryBlue : Colors.grey),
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

  Widget _buildPackageCard(Map<String, dynamic> pkg, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          image: DecorationImage(
            image: AssetImage(pkg['image']),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            // Rating
            Positioned(
              top: 15,
              left: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: AppColors.orangeAccent, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      pkg['rating'],
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom Info
            Positioned(
              bottom: 15,
              left: 15,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pkg['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pkg['subtitle'],
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Action Icon
            Positioned(
              bottom: 15,
              right: 15,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.bookmark_border, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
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
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Color(0xFFF0F0F0),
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
