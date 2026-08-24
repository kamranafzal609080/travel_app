import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/services/travel_service.dart';
import 'trip_flight_details_screen.dart';
import 'trip_hotel_modal.dart';

class PackageTripDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> packageData;

  const PackageTripDetailsScreen({super.key, required this.packageData});

  @override
  State<PackageTripDetailsScreen> createState() =>
      _PackageTripDetailsScreenState();
}

class _PackageTripDetailsScreenState extends State<PackageTripDetailsScreen> {
  final TravelService _travelService = TravelService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  PackageModel? _package;
  bool _isLoading = true;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _loadPackage();
  }

  Future<void> _loadPackage() async {
    final packageId =
        widget.packageData['packageId']?.toString() ??
        widget.packageData['id']?.toString() ??
        '';

    if (packageId.isEmpty) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final package = await _travelService.getPackageById(packageId);

      if (mounted) {
        setState(() {
          _package = package;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to load package details: $e')),
        );
      }
    }
  }

  String _stringValue(dynamic value, String fallback) {
    if (value == null) return fallback;
    final result = value.toString().trim();
    return result.isEmpty ? fallback : result;
  }

  DateTime? _dateValue(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date not available';

    const months = [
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

    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }

  String _formatFlightDate() {
    final startDate = _dateValue(widget.packageData['startDate']);

    if (startDate == null) {
      return 'Date not available';
    }

    return _formatDate(startDate);
  }

  List<String> _galleryImages() {
    final gallery = _package?.gallery;

    if (gallery == null || gallery.isEmpty) {
      final fallback = _stringValue(widget.packageData['image'], '');

      return fallback.isEmpty ? [] : [fallback];
    }

    return gallery.where((image) => image.trim().isNotEmpty).take(4).toList();
  }

  bool _isAsset(String path) {
    return path.startsWith('assets/');
  }

  Widget _imageWidget(String path, {BoxFit fit = BoxFit.cover}) {
    if (_isAsset(path)) {
      return Image.asset(
        path,
        fit: fit,
        errorBuilder: (_, __, ___) {
          return _imagePlaceholder();
        },
      );
    }

    return Image.network(
      path,
      fit: fit,
      errorBuilder: (_, __, ___) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF2C2C2C)
          : const Color(0xFFF1F4F6),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.secondaryGrey,
        ),
      ),
    );
  }

  List<String> _includedServices() {
    final included = _package?.included;

    if (included == null || included.isEmpty) {
      return ['hotel'];
    }

    return included.map((item) => item.toLowerCase()).toList();
  }

  bool _hasIncluded(String name) {
    return _includedServices().contains(name.toLowerCase());
  }

  Future<void> _cancelTrip() async {
    if (_isCancelling) return;

    final bookingId =
        widget.packageData['id']?.toString() ??
        widget.packageData['bookingId']?.toString() ??
        '';

    if (bookingId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking information is missing.')),
      );
      return;
    }

    final currentStatus = _stringValue(
      widget.packageData['bookingStatus'],
      'confirmed',
    );

    if (currentStatus.toLowerCase() == 'cancelled') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This trip is already cancelled.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel This Trip?'),
          content: const Text('Are you sure you want to cancel this trip?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      _isCancelling = true;
    });

    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'bookingStatus': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        _isCancelling = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip cancelled successfully.')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isCancelling = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to cancel trip: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _stringValue(
      _package?.title ?? widget.packageData['packageTitle'],
      'Package',
    );

    final location = _stringValue(
      _package?.location ?? widget.packageData['location'],
      'Location not available',
    );

    final description = _stringValue(
      _package?.description,
      'No trip description available.',
    );

    final rating = _package?.rating ?? widget.packageData['rating'] ?? 0;

    final mainImage = _stringValue(
      _package?.image ?? widget.packageData['packageImage'],
      '',
    );

    final gallery = _galleryImages();

    final isCancelled =
        _stringValue(
          widget.packageData['bookingStatus'],
          'confirmed',
        ).toLowerCase() ==
        'cancelled';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // ================= BACKGROUND IMAGE =================
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 400,
              child: mainImage.isNotEmpty
                  ? _imageWidget(mainImage)
                  : _imagePlaceholder(),
            ),
          ),

          // ================= CONTENT CARD =================
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 340),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(45),
                        topRight: Radius.circular(45),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HEADER
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            _actionButton(),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // LOCATION + RATING
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Color(0xFFFF685B),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                location,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryGrey,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: AppColors.orangeAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              rating.toString(),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // BOOKING DATE
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Flight :',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _formatFlightDate(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.secondaryGrey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 35),

                        // ABOUT TRIP
                        Text(
                          'About Trip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Color(0xFF7C858A),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // WHAT'S INCLUDED
                        Text(
                          "What's Included?",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _includedItem(
                              context: context,
                              icon: Icons.flight,
                              text: 'Flight',
                              enabled: _hasIncluded('flight'),
                              onTap: _hasIncluded('flight')
                                  ? () {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (context) =>
                                            const TripFlightDetailsScreen(),
                                      );
                                    }
                                  : null,
                            ),
                            _includedItem(
                              context: context,
                              icon: Icons.directions_car_outlined,
                              text: 'Transfer',
                              enabled: _hasIncluded('transfer'),
                            ),
                            _includedItem(
                              context: context,
                              icon: Icons.hotel_outlined,
                              text: 'Hotel',
                              enabled: _hasIncluded('hotel'),
                              onTap: _hasIncluded('hotel')
                                  ? () {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (context) =>
                                            const TripHotelModal(),
                                      );
                                    }
                                  : null,
                            ),
                            _includedItem(
                              context: context,
                              icon: Icons.restaurant_outlined,
                              text: 'Food',
                              enabled: _hasIncluded('food'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // GALLERY
                        Text(
                          'Image and Videos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 15),

                        _galleryLayout(gallery),

                        const SizedBox(height: 25),

                        Center(
                          child: Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? const Color(0xFF2C2C2C)
                                  : const Color(0xFFF3FAFF),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextButton(
                              onPressed: () {},
                              child: const Text(
                                'See all 200+ Photos',
                                style: TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 35),

                        // GOOGLE MAP
                        Text(
                          'Check in Map',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 15),

                        _buildMap(),

                        const SizedBox(height: 40),

                        // CANCEL
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isCancelled || _isCancelling
                                ? null
                                : _cancelTrip,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isCancelled
                                  ? Colors.grey.shade300
                                  : const Color(0xFFFFECEC),
                              foregroundColor: isCancelled
                                  ? Colors.grey
                                  : const Color(0xFFFF5E5E),
                              disabledBackgroundColor: Colors.grey.shade300,
                              disabledForegroundColor: Colors.grey,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                            ),
                            child: _isCancelling
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    isCancelled
                                        ? 'Trip Cancelled'
                                        : 'Cancel This Trip',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // BACK BUTTON
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: _circleButton(
              context: context,
              icon: Icons.arrow_back,
              onTap: () => Navigator.pop(context),
            ),
          ),

          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.15),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    // Static/dummy map preview for the trip details screen.
    // This intentionally does NOT use GoogleMap, so no Google Maps API
    // configuration is required for this screen.
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: double.infinity,
        height: 160,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/map.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF2C2C2C)
                      : const Color(0xFFF1F4F6),
                  alignment: Alignment.center,
                  child: const Text(
                    'Map Preview',
                    style: TextStyle(
                      color: AppColors.secondaryGrey,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),

            // Location marker shown over the dummy map.
            const Center(
              child: Icon(
                Icons.location_on,
                color: Color(0xFFFF685B),
                size: 38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _actionButton() {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.bookmark_border, size: 18, color: Colors.white),
    );
  }

  Widget _includedItem({
    required BuildContext context,
    required IconData icon,
    required String text,
    required bool enabled,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.35,
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF2C2C2C)
                    : const Color(0xFFF3FAFF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: AppColors.primaryBlue, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF697277),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _galleryLayout(List<String> images) {
    if (images.isEmpty) {
      return Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF2C2C2C)
              : const Color(0xFFF1F4F6),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Center(
          child: Text(
            'No images available',
            style: TextStyle(color: AppColors.secondaryGrey, fontSize: 13),
          ),
        ),
      );
    }

    final largeImage = images[0];
    final thumbnails = images.skip(1).take(3).toList();

    return SizedBox(
      height: 140,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _imageWidget(largeImage),
                  Container(color: Colors.black.withValues(alpha: 0.10)),
                  const Center(
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.play_arrow,
                        color: AppColors.primaryBlue,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: Column(
              children: List.generate(3, (index) {
                final image = index < thumbnails.length
                    ? thumbnails[index]
                    : null;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: index == 2 ? 0 : 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: image != null
                          ? _imageWidget(image)
                          : _imagePlaceholder(),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
