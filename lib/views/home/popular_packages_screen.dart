import 'package:flutter/material.dart';
import 'package_details_screen.dart';
class PopularPackagesScreen extends StatefulWidget {
  const PopularPackagesScreen({super.key});

  @override
  State<PopularPackagesScreen> createState() =>
      _PopularPackagesScreenState();
}

class _PopularPackagesScreenState extends State<PopularPackagesScreen> {
  String selectedSort = 'High Price';

  final List<Map<String, String>> packages = [
    {
      'title': 'The Blue House',
      'image': 'assets/images/popular_package.jpeg',
      'rating': '4.8',
      'duration': '2 days 3 night full package',
    },
    {
      'title': 'The Lind Boracay',
      'image': 'assets/images/package_1.jpeg',
      'rating': '4.7',
      'duration': '2 days 3 night full package',
    },
    {
      'title': 'Southern Resort',
      'image': 'assets/images/package_2.jpeg',
      'rating': '4.8',
      'duration': '2 days 3 night full package',
    },
    {
      'title': 'Luxury Holiday Resort',
      'image': 'assets/images/hotel_1.jpeg',
      'rating': '4.6',
      'duration': '3 days 4 night full package',
    },
  ];

  void _showSortMenu() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              alignment: const Alignment(0.72, -0.62),
              insetPadding: const EdgeInsets.all(20),
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox(
                width: 155,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _sortOption(
                        'High Price',
                        setDialogState,
                        dialogContext,
                      ),
                      _sortOption(
                        'Low Price',
                        setDialogState,
                        dialogContext,
                      ),
                      _sortOption(
                        'Trending Now',
                        setDialogState,
                        dialogContext,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sortOption(
      String title,
      StateSetter setDialogState,
      BuildContext dialogContext,
      ) {
    return InkWell(
      onTap: () {
        setDialogState(() {
          selectedSort = title;
        });

        setState(() {
          selectedSort = title;
        });

        Navigator.pop(dialogContext);
      },
      child: Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: selectedSort,
            activeColor: const Color(0xFF159FF5),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedSort = value;
              });

              Navigator.pop(dialogContext);
            },
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      size: 21,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Popular Packages',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // RESULT + SORT
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'Result found (80)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _showSortMenu,
                    child: const Icon(
                      Icons.swap_vert_rounded,
                      color: Color(0xFF159FF5),
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // PACKAGE LIST
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: packages.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final package = packages[index];

                  return _packageCard(
                    image: package['image']!,
                    title: package['title']!,
                    rating: package['rating']!,
                    duration: package['duration']!,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _packageCard({
    required String image,
    required String title,
    required String rating,
    required String duration,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PackageDetailsScreen(),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 175,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Package Image
              Image.asset(
                image,
                fit: BoxFit.cover,
              ),

              // Dark bottom gradient
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xB8000000),
                    ],
                  ),
                ),
              ),

              // Rating
              Positioned(
                top: 12,
                left: 12,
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star,
                        size: 13,
                        color: Color(0xFFFFB547),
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

              // Bookmark
              Positioned(
                right: 12,
                bottom: 14,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.30),
                    border: Border.all(
                      color: Colors.white,
                    ),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.bookmark_border,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),

              // Package Information
              Positioned(
                left: 14,
                right: 55,
                bottom: 15,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      duration,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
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
}
