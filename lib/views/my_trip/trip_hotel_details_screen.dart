import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';

class TripHotelDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> hotelData;

  const TripHotelDetailsScreen({
    super.key,
    required this.hotelData,
  });

  @override
  State<TripHotelDetailsScreen> createState() =>
      _TripHotelDetailsScreenState();
}

class _TripHotelDetailsScreenState
    extends State<TripHotelDetailsScreen> {
  bool _isCancelling = false;

  String _stringValue(
      String key,
      String fallback,
      ) {
    final value = widget.hotelData[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  String get _hotelName =>
      _stringValue('hotelName', 'Hotel');

  String get _image => _stringValue(
    'image',
    'assets/images/hotel_3.jpeg',
  );

  String get _location => _stringValue(
    'location',
    'Location unavailable',
  );

  String get _rating =>
      _stringValue('rating', '4.8');

  String get _price =>
      _stringValue('price', '0');

  String get _bookingId =>
      _stringValue('id', '');

  Future<void> _cancelHotel() async {
    if (_bookingId.isEmpty) {
      _showMessage(
        'Booking ID not found.',
        isError: true,
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel Hotel?'),
          content: Text(
            'Are you sure you want to cancel $_hotelName?',
          ),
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

    if (confirm != true) {
      return;
    }

    setState(() {
      _isCancelling = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(_bookingId)
          .update({
        'bookingStatus': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _showMessage(
        'Hotel cancelled successfully.',
      );

      await Future.delayed(
        const Duration(milliseconds: 700),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on FirebaseException catch (e) {
      if (!mounted) return;

      _showMessage(
        'Unable to cancel hotel: '
            '${e.message ?? 'Permission denied.'}',
        isError: true,
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Unable to cancel hotel.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCancelling = false;
        });
      }
    }
  }

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        isError ? Colors.redAccent : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // ==========================================================
          // HOTEL HEADER IMAGE
          // ==========================================================

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildHotelImage(),
          ),

          // ==========================================================
          // CONTENT
          // ==========================================================

          Positioned.fill(
            child: SingleChildScrollView(
              physics:
              const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 340),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surface,
                      borderRadius:
                      const BorderRadius.only(
                        topLeft:
                        Radius.circular(45),
                        topRight:
                        Radius.circular(45),
                      ),
                    ),
                    padding:
                    const EdgeInsets.fromLTRB(
                      24,
                      30,
                      24,
                      30,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        // ==================================================
                        // TITLE
                        // ==================================================

                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                _hotelName,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight:
                                  FontWeight.w800,
                                  color:
                                  Theme.of(
                                    context,
                                  )
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 15,
                            ),
                            _bookmarkButton(
                              context,
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        // ==================================================
                        // LOCATION + RATING
                        // ==================================================

                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color:
                              Color(0xFFFF685B),
                            ),
                            const SizedBox(
                              width: 4,
                            ),
                            Expanded(
                              child: Text(
                                _location,
                                style:
                                const TextStyle(
                                  fontSize: 12,
                                  color: AppColors
                                      .secondaryGrey,
                                  fontWeight:
                                  FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow:
                                TextOverflow
                                    .ellipsis,
                              ),
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: AppColors
                                  .orangeAccent,
                            ),
                            const SizedBox(
                              width: 4,
                            ),
                            Text(
                              _rating,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight:
                                FontWeight.w800,
                                color:
                                Theme.of(
                                  context,
                                )
                                    .colorScheme
                                    .onSurface,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        // ==================================================
                        // PRICE
                        // ==================================================

                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                '\$$_price',
                                style:
                                const TextStyle(
                                  color: AppColors
                                      .primaryBlue,
                                  fontSize: 16,
                                  fontWeight:
                                  FontWeight.w800,
                                ),
                              ),
                              const TextSpan(
                                text: '/Night',
                                style:
                                TextStyle(
                                  color: AppColors
                                      .secondaryGrey,
                                  fontSize: 12,
                                  fontWeight:
                                  FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(
                          height: 30,
                        ),

                        // ==================================================
                        // FACILITY
                        // ==================================================

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                          children: [
                            Text(
                              'Facility',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                FontWeight.w700,
                                color:
                                Theme.of(
                                  context,
                                )
                                    .colorScheme
                                    .onSurface,
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text(
                                'See All',
                                style:
                                TextStyle(
                                  color: AppColors
                                      .primaryBlue,
                                  fontSize: 13,
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                          children: [
                            _facilityItem(
                              context,
                              Icons.hotel,
                              '2 Bedroom',
                            ),
                            _facilityItem(
                              context,
                              Icons.restaurant,
                              'Food',
                            ),
                            _facilityItem(
                              context,
                              Icons.local_parking,
                              'Car Parking',
                            ),
                            _facilityItem(
                              context,
                              Icons.fitness_center,
                              'Gym',
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 35,
                        ),

                        // ==================================================
                        // ABOUT HOTEL
                        // ==================================================

                        Text(
                          'About Hotel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w700,
                            color:
                            Theme.of(
                              context,
                            )
                                .colorScheme
                                .onSurface,
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Text(
                          _stringValue(
                            'description',
                            'Enjoy a comfortable stay with excellent facilities and a memorable travel experience.',
                          ),
                          style:
                          const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Color(
                              0xFF7C858A,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 30,
                        ),

                        // ==================================================
                        // IMAGE AND VIDEOS
                        // ==================================================

                        Text(
                          'Image and Videos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w700,
                            color:
                            Theme.of(
                              context,
                            )
                                .colorScheme
                                .onSurface,
                          ),
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        _galleryLayout(),

                        const SizedBox(
                          height: 25,
                        ),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: TextButton(
                            onPressed: () {},
                            style:
                            TextButton.styleFrom(
                              backgroundColor:
                              Theme.of(
                                context,
                              ).brightness ==
                                  Brightness
                                      .dark
                                  ? const Color(
                                0xFF2C2C2C,
                              )
                                  : const Color(
                                0xFFF3FAFF,
                              ),
                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  24,
                                ),
                              ),
                            ),
                            child: const Text(
                              'See all 200+ Photos',
                              style:
                              TextStyle(
                                color: AppColors
                                    .primaryBlue,
                                fontSize: 13,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 35,
                        ),

                        // ==================================================
                        // MAP
                        // ==================================================

                        Text(
                          'Check in Map',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w700,
                            color:
                            Theme.of(
                              context,
                            )
                                .colorScheme
                                .onSurface,
                          ),
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        // ==================================================
                        // DUMMY MAP
                        // ==================================================

                        Container(
                          width: double.infinity,
                          height: 160,
                          clipBehavior:
                          Clip.antiAlias,
                          decoration:
                          BoxDecoration(
                            borderRadius:
                            BorderRadius
                                .circular(
                              20,
                            ),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/images/map.jpeg',
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (
                                    context,
                                    error,
                                    stackTrace,
                                    ) {
                                  return Container(
                                    color:
                                    const Color(
                                      0xFFE8EEF2,
                                    ),
                                    child:
                                    const Center(
                                      child: Icon(
                                        Icons
                                            .map_outlined,
                                        size: 50,
                                        color:
                                        Colors
                                            .grey,
                                      ),
                                    ),
                                  );
                                },
                              ),

                              // Map overlay
                              Container(
                                color: Colors.black
                                    .withValues(
                                  alpha: 0.08,
                                ),
                              ),

                              // Location pin
                              const Center(
                                child: Icon(
                                  Icons
                                      .location_on,
                                  size: 42,
                                  color:
                                  Color(
                                    0xFFFF5E5E,
                                  ),
                                ),
                              ),

                              // Location label
                              Positioned(
                                left: 15,
                                bottom: 15,
                                child:
                                Container(
                                  constraints:
                                  const BoxConstraints(
                                    maxWidth: 250,
                                  ),
                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    Colors.white,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      20,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize:
                                    MainAxisSize
                                        .min,
                                    children: [
                                      const Icon(
                                        Icons
                                            .location_on,
                                        size: 15,
                                        color:
                                        Color(
                                          0xFFFF5E5E,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      Flexible(
                                        child: Text(
                                          _location,
                                          maxLines:
                                          1,
                                          overflow:
                                          TextOverflow
                                              .ellipsis,
                                          style:
                                          const TextStyle(
                                            fontSize:
                                            11,
                                            fontWeight:
                                            FontWeight
                                                .w600,
                                            color: Colors
                                                .black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(
                          height: 40,
                        ),

                        // ==================================================
                        // CANCEL HOTEL
                        // ==================================================

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child:
                          ElevatedButton(
                            onPressed:
                            _isCancelling
                                ? null
                                : _cancelHotel,
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              const Color(
                                0xFFFFECEC,
                              ),
                              foregroundColor:
                              const Color(
                                0xFFFF5E5E,
                              ),
                              disabledBackgroundColor:
                              const Color(
                                0xFFFFECEC,
                              ),
                              elevation: 0,
                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  26,
                                ),
                              ),
                            ),
                            child: _isCancelling
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                              CircularProgressIndicator(
                                strokeWidth: 2,
                                color:
                                Color(
                                  0xFFFF5E5E,
                                ),
                              ),
                            )
                                : const Text(
                              'Cancel This Hotel',
                              style:
                              TextStyle(
                                fontSize: 14,
                                fontWeight:
                                FontWeight
                                    .w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==========================================================
          // BACK BUTTON
          // ==========================================================

          Positioned(
            top:
            MediaQuery.of(context)
                .padding
                .top +
                10,
            left: 20,
            child: _circleButton(
              context: context,
              icon: Icons.arrow_back,
              onTap: () =>
                  Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // HOTEL IMAGE
  // ================================================================

  Widget _buildHotelImage() {
    final image = _image;

    if (image.startsWith('http://') ||
        image.startsWith('https://')) {
      return Image.network(
        image,
        height: 400,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) {
          return _fallbackHotelImage();
        },
      );
    }

    return Image.asset(
      image,
      height: 400,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder:
          (context, error, stackTrace) {
        return _fallbackHotelImage();
      },
    );
  }

  Widget _fallbackHotelImage() {
    return Image.asset(
      'assets/images/hotel_3.jpeg',
      height: 400,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }

  // ================================================================
  // BACK BUTTON
  // ================================================================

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
        decoration:
        BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surface
              .withValues(
            alpha: 0.9,
          ),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context)
              .colorScheme
              .onSurface,
        ),
      ),
    );
  }

  // ================================================================
  // BOOKMARK
  // ================================================================

  Widget _bookmarkButton(
      BuildContext context,
      ) {
    return Container(
      width: 34,
      height: 34,
      decoration:
      BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surface,
        borderRadius:
        BorderRadius.circular(
          10,
        ),
        border: Border.all(
          color: Theme.of(context)
              .dividerColor,
          width: 1.5,
        ),
      ),
      child: const Icon(
        Icons.bookmark_border,
        size: 18,
        color: AppColors.primaryBlue,
      ),
    );
  }

  // ================================================================
  // FACILITY
  // ================================================================

  Widget _facilityItem(
      BuildContext context,
      IconData icon,
      String label,
      ) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration:
          BoxDecoration(
            color: Theme.of(context)
                .brightness ==
                Brightness.dark
                ? const Color(0xFF2C2C2C)
                : const Color(0xFFF3FAFF),
            borderRadius:
            BorderRadius.circular(
              15,
            ),
          ),
          child: Icon(
            icon,
            color:
            AppColors.secondaryGrey,
            size: 24,
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Text(
          label,
          style:
          const TextStyle(
            fontSize: 10,
            fontWeight:
            FontWeight.w500,
            color:
            AppColors.secondaryGrey,
          ),
        ),
      ],
    );
  }

  // ================================================================
  // GALLERY
  // ================================================================

  Widget _galleryLayout() {
    return SizedBox(
      height: 140,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius:
              BorderRadius.circular(
                15,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/hotel_4.jpeg',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    color: Colors.black
                        .withValues(
                      alpha: 0.15,
                    ),
                  ),
                  const Center(
                    child:
                    CircleAvatar(
                      radius: 18,
                      backgroundColor:
                      Colors.white,
                      child: Icon(
                        Icons.play_arrow,
                        color: AppColors
                            .primaryBlue,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            flex: 1,
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius:
                    BorderRadius
                        .circular(
                      15,
                    ),
                    child: Image.asset(
                      'assets/images/hotel_5.jpeg',
                      width:
                      double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 10,
                ),

                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child:
                        ClipRRect(
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),
                          child:
                          Image.asset(
                            'assets/images/hotel_6.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      Expanded(
                        child:
                        ClipRRect(
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),
                          child:
                          Image.asset(
                            'assets/images/hotel_7.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}