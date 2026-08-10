import 'package:flutter/material.dart';
import 'package:travel_app/views/flights/flight_list_screen.dart';
import 'package:travel_app/views/places/popular_places_screen.dart';
import 'package:travel_app/views/hotels/hotel_list_screen.dart';
import 'package:travel_app/views/my_trip/my_trip_packages_screen.dart';
import 'package:travel_app/views/saved/saved_screen.dart';
import 'package:travel_app/views/settings/settings_screen.dart';
import 'package:travel_app/views/search/search_screen.dart';
import 'popular_packages_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedCategory = 0;
  int selectedNav = 0;

  final Color primaryBlue = const Color(0xFF129CF3);
  final Color orange = const Color(0xFFFFB547);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // ================= BOTTOM NAV =================
      bottomNavigationBar: _bottomNavigation(),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= HEADER =================
              _header(),

              const SizedBox(height: 25),

              Text(
                'Explore The\nBeautiful World! ✈️',
                style: TextStyle(
                  fontSize: 25,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 22),

              // ================= SEARCH =================
              _searchBar(),

              const SizedBox(height: 20),

              // ================= CATEGORIES =================
              _categories(),

              const SizedBox(height: 22),

              // ================= PACKAGES =================
              _sectionHeader(
                title: '122 Packages',
                onSeeAll: () {},
              ),

              const SizedBox(height: 14),

              _packageCards(),

              const SizedBox(height: 28),

              // ================= POPULAR =================
              _sectionHeader(
                title: 'Popular Packages',
                onSeeAll: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const PopularPackagesScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 14),

              _popularPackage(),

              const SizedBox(height: 28),

              // ================= TOP PACKAGES =================
              _sectionHeader(
                title: 'Top Packages',
                onSeeAll: () {},
              ),

              const SizedBox(height: 14),

              _topPackage(
                image: 'assets/images/hotel_1.jpeg',
                title: 'Imperial Luxury Hotel',
                location: 'Queensland',
                price: '\$500/Night',
                rating: '4.9',
                reviews: '2K Review',
              ),

              const SizedBox(height: 12),

              _topPackage(
                image: 'assets/images/hotel_2.jpeg',
                title: 'Waikaboot Beach Hotel',
                location: 'New Zealand',
                price: '\$500/Night',
                rating: '4.8',
                reviews: '1.4K Review',
              ),

              const SizedBox(height: 12),

              _topPackage(
                image: 'assets/images/hotel_2.jpeg',
                title: 'Antlers Hilton Resort',
                location: 'Singapore',
                price: '\$500/Night',
                rating: '4.6',
                reviews: '920 Review',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _header() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            'assets/images/profile.png',
            width: 42,
            height: 42,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return Container(
                width: 42,
                height: 42,
                color: const Color(0xFFFFE4B8),
                child: const Icon(Icons.person),
              );
            },
          ),
        ),

        const SizedBox(width: 12),

        const Icon(
          Icons.location_on,
          size: 17,
          color: Color(0xFFFF685B),
        ),

        const SizedBox(width: 3),

        Text(
          'New York, USA',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),

        const Spacer(),

        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.grid_view_rounded,
            size: 21,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // SEARCH
  // =========================================================

  Widget _searchBar() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFE7E7E7),
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Row(
                children: [
                  SizedBox(width: 15),
                  Icon(
                    Icons.search,
                    size: 20,
                    color: Colors.grey,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Search packages',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFFFB547),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.tune_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // CATEGORIES
  // =========================================================

  Widget _categories() {
    final categories = [
      ['assets/icons/package.png', 'Packages', const PopularPackagesScreen()],
      ['assets/icons/flight.png', 'Flight', const FlightListScreen()],
      ['assets/icons/places.png', 'Places', const PopularPlacesScreen()],
      ['assets/icons/hotel.png', 'Hotel', const HotelListScreen()],
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(categories.length, (index) {
        final selected = selectedCategory == index;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedCategory = index;
            });
            if (categories[index][2] is Widget && categories[index][2] is! SizedBox) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => categories[index][2] as Widget),
              );
            }
          },
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 55,
                height: 55,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFEAF7FF)
                      : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? primaryBlue
                        : Theme.of(context).dividerColor,
                  ),
                ),
                child: Image.asset(
                  categories[index][0] as String,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                categories[index][1] as String,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                  selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? primaryBlue : Colors.grey,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // =========================================================
  // SECTION HEADER
  // =========================================================

  Widget _sectionHeader({
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            'See All',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primaryBlue,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // PACKAGE CARDS
  // =========================================================

  Widget _packageCards() {
    return SizedBox(
      height: 195,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          _packageCard(
            image: 'assets/images/package_1.jpeg',
            title: 'Apanemo Resort',
            location: 'East Falmouth',
            price: '\$500/Night',
            rating: '4.8',
          ),

          const SizedBox(width: 14),

          _packageCard(
            image: 'assets/images/package_2.jpeg',
            title: 'Laguna Resort',
            location: 'Santorini',
            price: '\$480/Night',
            rating: '4.7',
          ),
        ],
      ),
    );
  }

  Widget _packageCard({
    required String image,
    required String title,
    required String location,
    required String price,
    required String rating,
  }) {
    return SizedBox(
      width: 175,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  image,
                  width: 175,
                  height: 125,
                  fit: BoxFit.cover,
                ),
              ),

              Positioned(
                top: 9,
                left: 9,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFB547),
                        size: 13,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        rating,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Positioned(
                bottom: 9,
                right: 9,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: primaryBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.bookmark_border,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 4),

          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: Color(0xFFFF685B),
                size: 12,
              ),
              Expanded(
                child: Text(
                  location,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 9,
                  ),
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // POPULAR PACKAGE
  // =========================================================

  Widget _popularPackage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Image.asset(
            'assets/images/popular_package.jpeg',
            width: double.infinity,
            height: 180,
            fit: BoxFit.cover,
          ),

          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0xB0000000),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.star,
                    color: Color(0xFFFFB547),
                    size: 14,
                  ),
                  SizedBox(width: 3),
                  Text(
                    '4.8',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            right: 13,
            bottom: 13,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.bookmark_border,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),

          const Positioned(
            left: 15,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The Blue House',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '2 days 3 night full package',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // TOP PACKAGE LIST
  // =========================================================

  Widget _topPackage({
    required String image,
    required String title,
    required String location,
    required String price,
    required String rating,
    required String reviews,
  }) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            image,
            width: 95,
            height: 75,
            fit: BoxFit.cover,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 12,
                    color: Color(0xFFFF685B),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    location,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 9,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    price,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: Color(0xFFFFB547),
                    size: 13,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '$rating ($reviews)',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // BOTTOM NAVIGATION
  // =========================================================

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
            final selected = selectedNav == index;

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedNav = index;
                });
                if (index == 1) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MyTripPackagesScreen()),
                  );
                } else if (index == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SavedScreen()),
                  );
                } else if (index == 3) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsScreen()),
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
                      color: selected
                          ? primaryBlue
                          : Colors.grey,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items[index][1] as String,
                      style: TextStyle(
                        fontSize: 9,
                        color: selected
                            ? primaryBlue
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