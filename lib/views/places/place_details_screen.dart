import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/place_model.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'select_flight_screen.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final PlaceModel place;
  final bool isBookingState;

  const PlaceDetailsScreen({
    super.key,
    required this.place,
    this.isBookingState = false,
  });

  @override
  State<PlaceDetailsScreen> createState() =>
      _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  bool _isSaved = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
  }

  // ==============================================================
  // CHECK IF PLACE IS ALREADY SAVED
  // ==============================================================

  Future<void> _checkIfSaved() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('saved')
          .doc('${user.uid}_place_${widget.place.id}')
          .get();

      if (!mounted) return;

      setState(() {
        _isSaved = doc.exists;
      });
    } catch (e) {
      debugPrint('Error checking saved place: $e');
    }
  }

  // ==============================================================
  // SAVE / UNSAVE PLACE
  // ==============================================================

  Future<void> _toggleBookmark() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please login to save places.',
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
        .doc('${user.uid}_place_${widget.place.id}');

    try {
      // ============================================================
      // REMOVE
      // ============================================================

      if (_isSaved) {
        await docRef.delete();

        if (!mounted) return;

        setState(() {
          _isSaved = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Place removed from Saved.',
            ),
          ),
        );
      }

      // ============================================================
      // SAVE
      // ============================================================

      else {
        await docRef.set({
          'userId': user.uid,

          'itemId': widget.place.id,

          'itemType': 'place',

          'title': widget.place.title,

          'placeName': widget.place.title,

          'image': widget.place.image,

          'location': widget.place.location,

          'rating': widget.place.rating,

          'description': widget.place.description,

          'gallery': widget.place.gallery,

          'createdAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        setState(() {
          _isSaved = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Place saved successfully.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Error updating saved place: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update saved place: $e',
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
            child: widget.place.image.startsWith('assets/')
                ? Image.asset(
              widget.place.image,
              height: 400,
              fit: BoxFit.cover,
            )
                : Image.network(
              widget.place.image,
              height: 400,
              fit: BoxFit.cover,
              errorBuilder:
                  (context, error, stackTrace) {
                return Container(
                  height: 400,
                  color: Colors.grey[300],
                  child: const Icon(
                    Icons.image_not_supported,
                    size: 50,
                  ),
                );
              },
            ),
          ),

          // ========================================================
          // CONTENT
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
                                widget.place.title,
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

                            _bookmarkButton(),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        // ==================================================
                        // LOCATION + AVATARS + RATING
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

                            Text(
                              widget.place.location,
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

                            const Spacer(),

                            SizedBox(
                              width: 80,
                              height: 28,
                              child: Stack(
                                children: [
                                  _avatar(
                                    'assets/images/hotel_1.jpeg',
                                    0,
                                  ),
                                  _avatar(
                                    'assets/images/hotel_2.jpeg',
                                    16,
                                  ),
                                  _avatar(
                                    'assets/images/popular_package.jpeg',
                                    32,
                                  ),

                                  Positioned(
                                    left: 48,
                                    child:
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration:
                                      BoxDecoration(
                                        color: AppColors
                                            .orangeAccent,
                                        shape:
                                        BoxShape
                                            .circle,
                                        border:
                                        Border.all(
                                          color: Colors
                                              .white,
                                          width: 2,
                                        ),
                                      ),
                                      child:
                                      const Center(
                                        child: Text(
                                          '5K+',
                                          style:
                                          TextStyle(
                                            color: Colors
                                                .white,
                                            fontSize:
                                            7,
                                            fontWeight:
                                            FontWeight
                                                .bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            const Icon(
                              Icons.star,
                              size: 16,
                              color:
                              AppColors
                                  .orangeAccent,
                            ),

                            const SizedBox(
                              width: 4,
                            ),

                            Text(
                              widget.place.rating
                                  .toStringAsFixed(
                                1,
                              ),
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
                          height: 35,
                        ),

                        // ==================================================
                        // ABOUT
                        // ==================================================

                        Text(
                          'About ${widget.place.title.split(' ').take(2).join(' ')}',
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
                          widget.place.description
                              .isNotEmpty
                              ? widget.place
                              .description
                              : 'No description available for this place.',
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

                        if (widget
                            .place.gallery
                            .isNotEmpty) ...[
                          Text(
                            'Image and Videos',
                            style:
                            TextStyle(
                              fontSize: 16,
                              fontWeight:
                              FontWeight
                                  .w700,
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
                        ],

                        // ==================================================
                        // MAP
                        // ==================================================

                        if (!widget
                            .isBookingState) ...[
                          const SizedBox(
                            height: 20,
                          ),

                          Center(
                            child: Container(
                              width:
                              double.infinity,
                              height: 48,
                              decoration:
                              BoxDecoration(
                                color:
                                const Color(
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
                                  'See all ${widget.place.gallery.length > 4 ? widget.place.gallery.length : '200+'} Photos',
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
                              FontWeight
                                  .w700,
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                    SelectFlightScreen(
                                      place:
                                      widget.place,
                                    ),
                              ),
                            );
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
  // MAP
  // ================================================================

  Widget _buildMap() {
    return Container(
      width: double.infinity,
      height: 160,
      decoration:
      BoxDecoration(
        borderRadius:
        BorderRadius.circular(20),
        image:
        const DecorationImage(
          image: AssetImage(
            'assets/images/map.jpeg',
          ),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(
              alpha: 0.05,
            ),
            blurRadius: 10,
            offset:
            const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Container(
            decoration:
            BoxDecoration(
              borderRadius:
              BorderRadius.circular(
                20,
              ),
              color: AppColors
                  .primaryBlue
                  .withValues(
                alpha: 0.05,
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on,
                  color:
                  Color(0xFFFF685B),
                  size: 48,
                ),

                const SizedBox(
                  height: 4,
                ),

                Container(
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration:
                  BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius
                        .circular(
                      12,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withValues(
                          alpha: 0.15,
                        ),
                        blurRadius: 8,
                        offset:
                        const Offset(
                          0,
                          3,
                        ),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.place.title
                        .split(',')
                        .first,
                    style:
                    const TextStyle(
                      fontSize: 12,
                      fontWeight:
                      FontWeight
                          .w800,
                      color:
                      Color(0xFF1B1B1B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // BACK BUTTON
  // ================================================================

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    required BuildContext context,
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
          size: 18,
          color: AppColors
              .primaryBlue,
        ),
      ),
    );
  }

  // ================================================================
  // AVATAR
  // ================================================================

  Widget _avatar(
      String asset,
      double left,
      ) {
    return Positioned(
      left: left,
      child: Container(
        width: 26,
        height: 26,
        decoration:
        BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
          image:
          DecorationImage(
            image:
            asset.startsWith(
              'assets/',
            )
                ? AssetImage(asset)
            as ImageProvider
                : NetworkImage(asset),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // ================================================================
  // GALLERY
  // ================================================================

  Widget _galleryLayout() {
    final gallery =
        widget.place.gallery;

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
                15,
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
                        Icons
                            .play_arrow_rounded,
                        color: AppColors
                            .primaryBlue,
                        size: 30,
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

          if (gallery.length > 1)
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius:
                      BorderRadius
                          .circular(
                        12,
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
                          12,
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
                          12,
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
      ),
    );
  }

  // ================================================================
  // DISPLAY GALLERY IMAGE
  // ================================================================

  Widget _displayGalleryImage(
      String path,
      ) {
    return path.startsWith(
      'assets/',
    )
        ? Image.asset(
      path,
      fit: BoxFit.cover,
    )
        : Image.network(
      path,
      fit: BoxFit.cover,
      errorBuilder:
          (c, e, s) {
        return Container(
          color: Colors.grey,
        );
      },
    );
  }
}