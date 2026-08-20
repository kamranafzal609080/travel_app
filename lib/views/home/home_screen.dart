import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/models/user_model.dart';
import 'package:travel_app/services/travel_service.dart';
import 'package:travel_app/services/user_service.dart';
import 'package:travel_app/views/flights/flight_list_screen.dart';
import 'package:travel_app/views/places/popular_places_screen.dart';
import 'package:travel_app/views/hotels/hotel_list_screen.dart';
import 'package:travel_app/views/my_trip/my_trip_packages_screen.dart';
import 'package:travel_app/views/saved/saved_screen.dart';
import 'package:travel_app/views/settings/settings_screen.dart';
import 'package:travel_app/views/search/search_screen.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'popular_packages_screen.dart';
import 'package_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedCategory = 0;
  int selectedNav = 0;

  final TravelService _travelService = TravelService();
  final UserService _userService = UserService();

  UserModel? _userProfile;
  List<PackageModel> _packages = [];
  List<PackageModel> _topPackages = [];
  PackageModel? _featuredPackage;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final results = await Future.wait([
        if (user != null) _userService.getUserProfile(user.uid) else Future.value(null),
        _travelService.getPackages(),
        _travelService.getTopPackages(),
        _travelService.getFeaturedPackage(),
      ]);

      if (mounted) {
        setState(() {
          _userProfile = results[0] as UserModel?;
          _packages = results[1] as List<PackageModel>;
          _topPackages = results[2] as List<PackageModel>;
          _featuredPackage = results[3] as PackageModel?;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('HomeScreen Error: $e');
      if (mounted) {
        setState(() {
          _error = 'Error: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _bottomNavigation(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                _searchBar(),
                const SizedBox(height: 20),
                _categories(),
                const SizedBox(height: 22),
                
                // Packages Section
                _sectionHeader(
                  title: '${_packages.length} Packages',
                  onSeeAll: () {},
                ),
                const SizedBox(height: 14),
                _packageCardsList(),
                const SizedBox(height: 28),

                // Popular Packages Section
                _sectionHeader(
                  title: 'Popular Packages',
                  onSeeAll: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PopularPackagesScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                _featuredPackageCard(),
                const SizedBox(height: 28),

                // Top Packages Section
                _sectionHeader(
                  title: 'Top Packages',
                  onSeeAll: () {},
                ),
                const SizedBox(height: 14),
                _topPackagesList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: _userProfile?.profileImage.isNotEmpty == true
              ? Image.network(
                  _userProfile!.profileImage,
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                )
              : Container(
                  width: 42,
                  height: 42,
                  color: const Color(0xFFFFE4B8),
                  child: const Icon(Icons.person),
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
          'New York, USA', // Could be dynamic if location service is added
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
          child: Container(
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
        ),
      ],
    );
  }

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
                        ? AppColors.primaryBlue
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
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.primaryBlue : Colors.grey,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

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
          child: const Text(
            'See All',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _packageCardsList() {
    if (_packages.isEmpty) {
      return const SizedBox(
        height: 195,
        child: Center(child: Text('No packages available')),
      );
    }
    return SizedBox(
      height: 195,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _packages.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final package = _packages[index];
          return _packageCard(package);
        },
      ),
    );
  }

  Widget _packageCard(PackageModel package) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PackageDetailsScreen(package: package),
          ),
        );
      },
      child: SizedBox(
        width: 175,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: package.image.startsWith('assets/')
                      ? Image.asset(
                          package.image,
                          width: 175,
                          height: 125,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          package.image,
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
                          package.rating.toString(),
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
                      color: AppColors.primaryBlue,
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
              package.title,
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
                    package.location,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 9,
                    ),
                  ),
                ),
                Text(
                  '\$${package.price.toInt()}/${package.priceUnit}',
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
    );
  }

  Widget _featuredPackageCard() {
    final package = _featuredPackage;
    if (package == null) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No featured package')),
      );
    }
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PackageDetailsScreen(package: package),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            package.image.startsWith('assets/')
                ? Image.asset(
                    package.image,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    package.image,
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
                child: Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Color(0xFFFFB547),
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      package.rating.toString(),
                      style: const TextStyle(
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
            Positioned(
              left: 15,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    package.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    package.duration,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topPackagesList() {
    if (_topPackages.isEmpty) {
      return const Center(child: Text('No top packages available'));
    }
    return Column(
      children: _topPackages.map((package) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: () {
             Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PackageDetailsScreen(package: package),
              ),
            );
          },
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: package.image.startsWith('assets/')
                    ? Image.asset(
                        package.image,
                        width: 95,
                        height: 75,
                        fit: BoxFit.cover,
                      )
                    : Image.network(
                        package.image,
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
                      package.title,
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
                          package.location,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 9,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '\$${package.price.toInt()}/${package.priceUnit}',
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
                          '${package.rating} (${package.reviews})',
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
          ),
        ),
      )).toList(),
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
                    MaterialPageRoute(builder: (context) => const SettingsScreen()),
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
