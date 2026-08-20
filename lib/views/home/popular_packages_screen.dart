import 'package:flutter/material.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/services/travel_service.dart';
import 'package_details_screen.dart';

class PopularPackagesScreen extends StatefulWidget {
  const PopularPackagesScreen({super.key});

  @override
  State<PopularPackagesScreen> createState() => _PopularPackagesScreenState();
}

class _PopularPackagesScreenState extends State<PopularPackagesScreen> {
  String selectedSort = 'High Price';
  final TravelService _travelService = TravelService();
  List<PackageModel> _packages = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final packages = await _travelService.getPopularPackages();
      if (mounted) {
        setState(() {
          _packages = packages;
          _applySort();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load packages';
          _isLoading = false;
        });
      }
    }
  }

  void _applySort() {
    if (selectedSort == 'High Price') {
      _packages.sort((a, b) => b.price.compareTo(a.price));
    } else if (selectedSort == 'Low Price') {
      _packages.sort((a, b) => a.price.compareTo(b.price));
    }
    // 'Trending Now' logic could be added here if there's a trending score
  }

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
          _applySort();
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
                _applySort();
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

            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Expanded(child: Center(child: Text(_error!)))
            else ...[
              // RESULT + SORT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      'Result found (${_packages.length})',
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
                child: _packages.isEmpty
                    ? const Center(child: Text('No packages found'))
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: _packages.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final package = _packages[index];
                          return _packageCard(package);
                        },
                      ),
              ),
            ],
          ],
        ),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 175,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Package Image
              package.image.startsWith('assets/')
                  ? Image.asset(
                      package.image,
                      fit: BoxFit.cover,
                    )
                  : Image.network(
                      package.image,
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
                      package.title,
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
                      package.duration,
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
