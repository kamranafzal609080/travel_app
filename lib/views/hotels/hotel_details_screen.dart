import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/widgets/primary_button.dart';

import 'hotel_confirmation_screen.dart';

class HotelDetailsScreen extends StatefulWidget {
  final PackageModel hotel;
  final bool isBookingState;

  const HotelDetailsScreen({
    super.key,
    required this.hotel,
    this.isBookingState = false,
  });

  @override
  State<HotelDetailsScreen> createState() =>
      _HotelDetailsScreenState();
}

class _HotelDetailsScreenState
    extends State<HotelDetailsScreen> {
  late bool _isBooking;

  bool _isSaved = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _isBooking = widget.isBookingState;

    _checkIfSaved();
  }

  // ============================================================
  // CHECK IF HOTEL IS SAVED
  // ============================================================

  Future<void> _checkIfSaved() async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('saved')
          .doc(
        '${user.uid}_hotel_${widget.hotel.id}',
      )
          .get();

      if (!mounted) return;

      setState(() {
        _isSaved = doc.exists;
      });
    } catch (e) {
      debugPrint(
        'Error checking saved hotel: $e',
      );
    }
  }

  // ============================================================
  // SAVE / UNSAVE HOTEL
  // ============================================================

  Future<void> _toggleBookmark() async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please login to save hotels.',
          ),
        ),
      );

      return;
    }

    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final docRef = FirebaseFirestore.instance
        .collection('saved')
        .doc(
      '${user.uid}_hotel_${widget.hotel.id}',
    );

    try {
      if (_isSaved) {
        // ========================================================
        // REMOVE HOTEL
        // ========================================================

        await docRef.delete();

        if (!mounted) return;

        setState(() {
          _isSaved = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Hotel removed from Saved.',
            ),
          ),
        );
      } else {
        // ========================================================
        // SAVE HOTEL
        // ========================================================

        await docRef.set({
          'userId': user.uid,

          'itemId': widget.hotel.id,

          'itemType': 'hotel',

          'title': widget.hotel.title,

          'hotelName': widget.hotel.title,

          'image': widget.hotel.image,

          'location': widget.hotel.location,

          'price': widget.hotel.price,

          'priceUnit': widget.hotel.priceUnit,

          'rating': widget.hotel.rating,

          'description':
          widget.hotel.description,

          'gallery': widget.hotel.gallery,

          'latitude':
          widget.hotel.latitude,

          'longitude':
          widget.hotel.longitude,

          'createdAt':
          FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        setState(() {
          _isSaved = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Hotel saved successfully.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Error updating saved hotel: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update saved hotel: $e',
          ),
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context).scaffoldBackgroundColor,

      body: Stack(
        children: [
          // ========================================================
          // BACKGROUND IMAGE
          // ========================================================

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child:
            widget.hotel.image.startsWith(
              'assets/',
            )
                ? Image.asset(
              widget.hotel.image,
              height: 400,
              fit: BoxFit.cover,
            )
                : Image.network(
              widget.hotel.image,
              height: 400,
              fit: BoxFit.cover,
              errorBuilder:
                  (
                  context,
                  error,
                  stackTrace,
                  ) =>
                  Container(
                    height: 400,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons
                          .image_not_supported,
                      size: 50,
                    ),
                  ),
            ),
          ),

          // ========================================================
          // CONTENT CARD
          // ========================================================

          Positioned.fill(
            child: SingleChildScrollView(
              physics:
              const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(
                    height: 340,
                  ),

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
                        // HEADER
                        // ==================================================

                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.hotel.title,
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
                              width: 8,
                            ),

                            const Icon(
                              Icons.star,
                              size: 18,
                              color:
                              AppColors
                                  .orangeAccent,
                            ),

                            const SizedBox(
                              width: 4,
                            ),

                            Text(
                              widget.hotel.rating
                                  .toString(),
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
                        // LOCATION + PRICE
                        // ==================================================

                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color:
                              Color(
                                0xFFFF685B,
                              ),
                            ),

                            const SizedBox(
                              width: 4,
                            ),

                            Expanded(
                              child: Text(
                                widget.hotel
                                    .location,
                                maxLines: 1,
                                overflow:
                                TextOverflow
                                    .ellipsis,
                                style:
                                const TextStyle(
                                  fontSize: 12,
                                  color: AppColors
                                      .secondaryGrey,
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                    '\$${widget.hotel.price.toInt()}',
                                    style:
                                    const TextStyle(
                                      color: AppColors
                                          .primaryBlue,
                                      fontSize: 16,
                                      fontWeight:
                                      FontWeight
                                          .w800,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                    '/${widget.hotel.priceUnit}',
                                    style:
                                    const TextStyle(
                                      color: AppColors
                                          .secondaryGrey,
                                      fontSize: 12,
                                      fontWeight:
                                      FontWeight
                                          .w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
                              child:
                              const Text(
                                'See All',
                                style:
                                TextStyle(
                                  color: AppColors
                                      .primaryBlue,
                                  fontSize: 13,
                                  fontWeight:
                                  FontWeight
                                      .w600,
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
                              Icons.hotel,
                              '2 Bedroom',
                            ),
                            _facilityItem(
                              Icons.restaurant,
                              'Food',
                            ),
                            _facilityItem(
                              Icons.local_parking,
                              'Car Parking',
                            ),
                            _facilityItem(
                              Icons.fitness_center,
                              'Gym',
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 35,
                        ),

                        // ==================================================
                        // ABOUT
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
                          widget.hotel
                              .description,
                          style:
                          const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color:
                            Color(
                              0xFF7C858A,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 30,
                        ),

                        // ==================================================
                        // GALLERY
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

                        // ==================================================
                        // MAP
                        // ==================================================

                        if (!_isBooking) ...[
                          Center(
                            child: Container(
                              width: double.infinity,
                              height: 48,
                              decoration:
                              BoxDecoration(
                                color: Theme.of(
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
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  24,
                                ),
                              ),
                              child:
                              TextButton(
                                onPressed: () {},
                                child:
                                Text(
                                  'See all ${widget.hotel.gallery.length > 4 ? widget.hotel.gallery.length : '200+'} Photos',
                                  style:
                                  const TextStyle(
                                    color: AppColors
                                        .primaryBlue,
                                    fontSize: 13,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 35,
                          ),

                          Text(
                            'Check in Map',
                            style:
                            TextStyle(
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

                          _buildMap(),

                          const SizedBox(
                            height: 40,
                          ),
                        ],

                        // ==================================================
                        // BOOK NOW
                        // ==================================================

                        PrimaryButton(
                          text: 'Book Now',
                          onPressed: () {
                            if (!_isBooking) {
                              setState(() {
                                _isBooking = true;
                              });
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                      HotelConfirmationScreen(
                                        hotel:
                                        widget.hotel,
                                      ),
                                ),
                              );
                            }
                          },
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

          // ========================================================
          // BACK BUTTON
          // ========================================================

          Positioned(
            top:
            MediaQuery.of(context)
                .padding
                .top +
                10,
            left: 20,
            child: _circleButton(
              icon: Icons.arrow_back,
              onTap: () =>
                  Navigator.pop(context),
            ),
          ),

          // ========================================================
          // BOOKMARK BUTTON
          // ========================================================

          Positioned(
            top:
            MediaQuery.of(context)
                .padding
                .top +
                10,
            right: 20,
            child: _bookmarkButton(),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // MAP
  // ================================================================

  Widget _buildMap() {
    if (widget.hotel.latitude ==
        null ||
        widget.hotel.longitude ==
            null ||
        (widget.hotel.latitude == 0.0 &&
            widget.hotel.longitude ==
                0.0)) {
      return Container(
        width: double.infinity,
        height: 160,
        decoration:
        BoxDecoration(
          color: Theme.of(context)
              .brightness ==
              Brightness.dark
              ? const Color(0xFF2C2C2C)
              : const Color(0xFFF3FAFF),
          borderRadius:
          BorderRadius.circular(
            20,
          ),
        ),
        child: const Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined,
              color:
              AppColors.secondaryGrey,
              size: 32,
            ),
            SizedBox(
              height: 8,
            ),
            Text(
              'Map unavailable',
              style: TextStyle(
                color:
                AppColors.secondaryGrey,
                fontSize: 13,
                fontWeight:
                FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    final LatLng position =
    LatLng(
      widget.hotel.latitude!,
      widget.hotel.longitude!,
    );

    return ClipRRect(
      borderRadius:
      BorderRadius.circular(
        20,
      ),
      child: SizedBox(
        height: 160,
        width: double.infinity,
        child: GoogleMap(
          key: ValueKey(
            '${widget.hotel.id}_${widget.hotel.latitude}_${widget.hotel.longitude}',
          ),
          initialCameraPosition:
          CameraPosition(
            target: position,
            zoom: 15,
          ),
          markers: {
            Marker(
              markerId:
              MarkerId(
                widget.hotel.id,
              ),
              position:
              position,
              infoWindow:
              InfoWindow(
                title:
                widget.hotel.title,
              ),
            ),
          },
          zoomControlsEnabled:
          false,
          mapToolbarEnabled:
          false,
          myLocationButtonEnabled:
          false,
          compassEnabled:
          false,
          mapType:
          MapType.normal,
        ),
      ),
    );
  }

  // ================================================================
  // BACK BUTTON
  // ================================================================

  Widget _circleButton({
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

  Widget _bookmarkButton() {
    return GestureDetector(
      onTap: _toggleBookmark,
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
        child: _isSaving
            ? const SizedBox(
          width: 18,
          height: 18,
          child:
          CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors
                .primaryBlue,
          ),
        )
            : Icon(
          _isSaved
              ? Icons.bookmark
              : Icons.bookmark_border,
          size: 20,
          color: AppColors
              .primaryBlue,
        ),
      ),
    );
  }

  // ================================================================
  // FACILITY
  // ================================================================

  Widget _facilityItem(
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
                ? const Color(
              0xFF2C2C2C,
            )
                : const Color(
              0xFFF3FAFF,
            ),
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
    final gallery =
        widget.hotel.gallery;

    if (gallery.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 160,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius:
              BorderRadius.circular(
                20,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _displayGalleryImage(
                    gallery[0],
                  ),
                  Container(
                    color: Colors.black
                        .withValues(
                      alpha: 0.1,
                    ),
                  ),
                  const Center(
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor:
                      Colors.white,
                      child: Icon(
                        Icons.play_arrow,
                        color: AppColors
                            .primaryBlue,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (gallery.length > 1) ...[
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
                      child:
                      _displayGalleryImage(
                        gallery[1],
                      ),
                    ),
                  ),

                  if (gallery.length >
                      2) ...[
                    const SizedBox(
                      height: 8,
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius:
                        BorderRadius
                            .circular(
                          15,
                        ),
                        child:
                        _displayGalleryImage(
                          gallery[2],
                        ),
                      ),
                    ),
                  ],

                  if (gallery.length >
                      3) ...[
                    const SizedBox(
                      height: 8,
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius:
                        BorderRadius
                            .circular(
                          15,
                        ),
                        child:
                        _displayGalleryImage(
                          gallery[3],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ================================================================
  // DISPLAY IMAGE
  // ================================================================

  Widget _displayGalleryImage(
      String path,
      ) {
    if (path.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: const Icon(
          Icons.image_not_supported,
          color: Colors.grey,
        ),
      );
    }

    if (path.startsWith(
      'assets/',
    )) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder:
            (
            context,
            error,
            stackTrace,
            ) =>
            Container(
              color: Colors.grey[200],
              child: const Icon(
                Icons.broken_image,
                color: Colors.grey,
              ),
            ),
      );
    }

    return Image.network(
      path,
      fit: BoxFit.cover,
      errorBuilder:
          (
          context,
          error,
          stackTrace,
          ) =>
          Container(
            color: Colors.grey[200],
            child: const Icon(
              Icons.broken_image,
              color: Colors.grey,
            ),
          ),
    );
  }
}