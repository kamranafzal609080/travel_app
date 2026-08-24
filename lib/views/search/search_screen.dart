import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  // ============================================================
  // RECENT SEARCHES
  // ============================================================

  List<String> _recentSearches = [
    'Imperial Hotel',
    'Hotel radission blue',
    'Alishan resort center',
    'Mangrove resort',
    'Singapore places',
  ];

  // ============================================================
  // SEARCH DATA
  // ============================================================

  final List<Map<String, dynamic>> _allData = [
    {
      'name': 'Ocean Sea Beach',
      'location': 'Bangkok, Thailand',
      'rating': '4.8',
      'price': '30',
      'image': 'assets/images/hotel_1.jpeg',
      'category': 'Hotel',
    },
    {
      'name': 'Inani Sea Beach',
      'location': 'Cox Bazar, Bangladesh',
      'rating': '4.7',
      'price': '45',
      'image': 'assets/images/hotel_2.jpeg',
      'category': 'Hotel',
    },
    {
      'name': 'The Golden Beach',
      'location': 'Bangkok, Thailand',
      'rating': '4.8',
      'price': '17.25',
      'image': 'assets/images/mytrip_hotel_1.jpeg',
      'category': 'Hotel',
    },
    {
      'name': 'Jammu Kashmir',
      'location': 'Kashmir, Pakistan',
      'rating': '4.8',
      'price': '80',
      'image': 'assets/images/popular_package.jpeg',
      'category': 'Package',
    },
    {
      'name': 'Rome, Italy',
      'location': 'Rome, Italy',
      'rating': '4.7',
      'price': '120',
      'image': 'assets/images/popular_package.jpeg',
      'category': 'Package',
    },
  ];

  List<Map<String, dynamic>> _filteredResults = [];

  bool _isSearching = false;

  // ============================================================
  // FILTER VALUES
  // ============================================================

  String _selectedCategory = 'All';

  RangeValues _priceRange =
  const RangeValues(20, 200);

  String _selectedSort = 'Most Visited';

  String _selectedRating = 'All';

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _searchController.addListener(
      _onSearchChanged,
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _searchController.removeListener(
      _onSearchChanged,
    );

    _searchController.dispose();
    _searchFocusNode.dispose();

    super.dispose();
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _onSearchChanged() {
    final query =
    _searchController.text.trim();

    setState(() {
      if (query.isEmpty) {
        _isSearching = false;
        _filteredResults = [];
      } else {
        _isSearching = true;
        _applyFilters();
      }
    });
  }

  // ============================================================
  // APPLY SEARCH + FILTERS
  // ============================================================

  void _applyFilters() {
    final query =
    _searchController.text
        .trim()
        .toLowerCase();

    _filteredResults = _allData.where((item) {
      final name =
      item['name']
          .toString()
          .toLowerCase();

      final location =
      item['location']
          .toString()
          .toLowerCase();

      final category =
      item['category']
          .toString();

      final rating =
          double.tryParse(
            item['rating']
                .toString(),
          ) ??
              0;

      final price =
          double.tryParse(
            item['price']
                .toString(),
          ) ??
              0;

      // Search
      final matchesSearch =
          name.contains(query) ||
              location.contains(query);

      // Category
      final matchesCategory =
          _selectedCategory == 'All' ||
              category == _selectedCategory;

      // Price
      final matchesPrice =
          price >= _priceRange.start &&
              price <= _priceRange.end;

      // Rating
      bool matchesRating = true;

      if (_selectedRating != 'All') {
        final selectedRating =
            double.tryParse(
              _selectedRating,
            ) ??
                0;

        matchesRating =
            rating >= selectedRating;
      }

      return matchesSearch &&
          matchesCategory &&
          matchesPrice &&
          matchesRating;
    }).toList();

    // ==========================================================
    // SORT
    // ==========================================================

    if (_selectedSort == 'Popular' ||
        _selectedSort == 'Most Visited') {
      _filteredResults.sort(
            (a, b) {
          final ratingA =
              double.tryParse(
                a['rating']
                    .toString(),
              ) ??
                  0;

          final ratingB =
              double.tryParse(
                b['rating']
                    .toString(),
              ) ??
                  0;

          return ratingB.compareTo(
            ratingA,
          );
        },
      );
    }

    if (_selectedSort == 'Trending Now') {
      _filteredResults.sort(
            (a, b) {
          final priceA =
              double.tryParse(
                a['price']
                    .toString(),
              ) ??
                  0;

          final priceB =
              double.tryParse(
                b['price']
                    .toString(),
              ) ??
                  0;

          return priceB.compareTo(
            priceA,
          );
        },
      );
    }
  }

  // ============================================================
  // SHOW FILTER
  // ============================================================

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
      Colors.transparent,
      builder: (context) {
        return _FilterBottomSheet(
          initialCategory:
          _selectedCategory,
          initialPriceRange:
          _priceRange,
          initialSort:
          _selectedSort,
          initialRating:
          _selectedRating,
          onApply: (
              category,
              priceRange,
              sort,
              rating,
              ) {
            setState(() {
              _selectedCategory =
                  category;

              _priceRange =
                  priceRange;

              _selectedSort =
                  sort;

              _selectedRating =
                  rating;

              if (_searchController
                  .text
                  .trim()
                  .isNotEmpty) {
                _applyFilters();
              }
            });
          },
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context)
          .scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor:
        Theme.of(context)
            .scaffoldBackgroundColor,
        elevation: 0,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color:
            Theme.of(context)
                .colorScheme
                .onSurface,
          ),
          onPressed: () =>
              Navigator.pop(context),
        ),

        title: Text(
          'Search',
          style: TextStyle(
            fontSize: 18,
            fontWeight:
            FontWeight.w700,
            color:
            Theme.of(context)
                .colorScheme
                .onSurface,
          ),
        ),

        centerTitle: true,
      ),

      body: Column(
        children: [
          // ========================================================
          // SEARCH BAR
          // ========================================================

          Padding(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 10,
            ),

            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,

                    decoration:
                    BoxDecoration(
                      color:
                      Theme.of(context)
                          .colorScheme
                          .surface,

                      borderRadius:
                      BorderRadius.circular(
                        20,
                      ),
                    ),

                    child: TextField(
                      controller:
                      _searchController,

                      focusNode:
                      _searchFocusNode,

                      autofocus: true,

                      textInputAction:
                      TextInputAction.search,

                      decoration:
                      const InputDecoration(
                        border:
                        InputBorder.none,

                        prefixIcon:
                        Icon(
                          Icons.search,
                          color: AppColors
                              .secondaryGrey,
                        ),

                        hintText:
                        'Search hotels, packages...',

                        hintStyle:
                        TextStyle(
                          color: AppColors
                              .secondaryGrey,
                          fontSize: 13,
                        ),

                        contentPadding:
                        EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                GestureDetector(
                  onTap:
                  _showFilterSheet,

                  child: Container(
                    width: 50,
                    height: 50,

                    decoration:
                    BoxDecoration(
                      color:
                      const Color(
                        0xFFFFB547,
                      ),

                      borderRadius:
                      BorderRadius.circular(
                        15,
                      ),
                    ),

                    child: const Icon(
                      Icons.tune_rounded,
                      color:
                      Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child:
            _buildContent(),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CONTENT
  // ============================================================

  Widget _buildContent() {
    if (!_isSearching) {
      return _buildRecentSearches();
    }

    if (_filteredResults.isEmpty) {
      return _buildNoResults();
    }

    return _buildResultsList();
  }

  // ============================================================
  // RECENT SEARCHES
  // ============================================================

  Widget _buildRecentSearches() {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 24,
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          const SizedBox(
            height: 20,
          ),

          Row(
            mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

            children: [
              Text(
                'Recent',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.w700,
                  color:
                  Theme.of(context)
                      .colorScheme
                      .onSurface,
                ),
              ),

              TextButton(
                onPressed: () {
                  setState(() {
                    _recentSearches.clear();
                  });
                },

                child: const Text(
                  'Clear All',
                  style:
                  TextStyle(
                    color:
                    AppColors
                        .primaryBlue,
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child:
            _recentSearches.isEmpty
                ? const Center(
              child: Text(
                'No recent searches',
              ),
            )
                : ListView.builder(
              itemCount:
              _recentSearches
                  .length,

              itemBuilder:
                  (
                  context,
                  index,
                  ) {
                return ListTile(
                  contentPadding:
                  EdgeInsets.zero,

                  leading:
                  const Icon(
                    Icons.history,
                    color: AppColors
                        .secondaryGrey,
                  ),

                  title: Text(
                    _recentSearches[
                    index],
                  ),

                  trailing:
                  IconButton(
                    icon:
                    const Icon(
                      Icons.close,
                      size: 16,
                    ),

                    onPressed:
                        () {
                      setState(
                            () {
                          _recentSearches
                              .removeAt(
                            index,
                          );
                        },
                      );
                    },
                  ),

                  onTap: () {
                    _searchController
                        .text =
                    _recentSearches[
                    index];

                    _searchController
                        .selection =
                        TextSelection
                            .fromPosition(
                          TextPosition(
                            offset:
                            _searchController
                                .text
                                .length,
                          ),
                        );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NO RESULTS
  // ============================================================

  Widget _buildNoResults() {
    final query =
    _searchController.text.trim();

    return SingleChildScrollView(
      child: Padding(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 24,
        ),

        child: Column(
          children: [
            const SizedBox(
              height: 20,
            ),

            Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceBetween,

              children: [
                Expanded(
                  child: Text(
                    'Results for "$query"',
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,

                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),

                const Text(
                  '0 found',
                  style:
                  TextStyle(
                    color: AppColors
                        .secondaryGrey,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 70,
            ),

            Container(
              width: 150,
              height: 150,

              decoration:
              const BoxDecoration(
                color:
                Color(0xFFF3FAFF),
                shape:
                BoxShape.circle,
              ),

              child: const Icon(
                Icons.search_rounded,
                size: 80,
                color:
                AppColors
                    .primaryBlue,
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            const Text(
              'Not Found',
              style:
              TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            const Text(
              'Sorry, the keyword you entered cannot be found. Please check again or search with another keyword.',
              textAlign:
              TextAlign.center,

              style:
              TextStyle(
                color:
                AppColors
                    .secondaryGrey,
                height: 1.5,
              ),
            ),

            const SizedBox(
              height: 30,
            ),

            OutlinedButton(
              onPressed: () {
                _searchController.clear();

                _searchFocusNode
                    .requestFocus();
              },

              child:
              const Text(
                'Search Again',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // RESULTS LIST
  // ============================================================

  Widget _buildResultsList() {
    final query =
    _searchController.text.trim();

    return Padding(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 24,
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          const SizedBox(
            height: 18,
          ),

          Row(
            mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

            children: [
              Expanded(
                child: Text(
                  'Results for "$query"',
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,

                  style:
                  const TextStyle(
                    fontSize: 15,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
              ),

              Text(
                '${_filteredResults.length} found',
                style:
                const TextStyle(
                  color: AppColors
                      .secondaryGrey,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 18,
          ),

          Expanded(
            child:
            ListView.separated(
              physics:
              const BouncingScrollPhysics(),

              padding:
              const EdgeInsets.only(
                bottom: 20,
              ),

              itemCount:
              _filteredResults.length,

              separatorBuilder:
                  (context, index) =>
              const SizedBox(
                height: 18,
              ),

              itemBuilder:
                  (
                  context,
                  index,
                  ) {
                return _buildSearchResultCard(
                  _filteredResults[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RESULT CARD
  // ============================================================

  Widget _buildSearchResultCard(
      Map<String, dynamic> item,
      ) {
    final imagePath =
    item['image'].toString();

    final name =
    item['name'].toString();

    final location =
    item['location'].toString();

    final rating =
    item['rating'].toString();

    return Container(
      height: 145,

      decoration:
      BoxDecoration(
        borderRadius:
        BorderRadius.circular(
          22,
        ),

        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withValues(
              alpha: 0.10,
            ),

            blurRadius: 10,

            offset:
            const Offset(
              0,
              4,
            ),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius:
        BorderRadius.circular(
          22,
        ),

        child: Stack(
          fit: StackFit.expand,

          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,

              errorBuilder:
                  (
                  context,
                  error,
                  stackTrace,
                  ) {
                return Container(
                  color:
                  Colors.grey.shade300,
                );
              },
            ),

            // Dark bottom gradient
            Container(
              decoration:
              const BoxDecoration(
                gradient:
                LinearGradient(
                  begin:
                  Alignment.topCenter,

                  end:
                  Alignment.bottomCenter,

                  colors: [
                    Colors.transparent,
                    Color(0x55000000),
                    Color(0xDD000000),
                  ],

                  stops: [
                    0.30,
                    0.65,
                    1.0,
                  ],
                ),
              ),
            ),

            // Rating
            Positioned(
              top: 12,
              left: 12,

              child: Container(
                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),

                decoration:
                BoxDecoration(
                  color:
                  Colors.white,

                  borderRadius:
                  BorderRadius.circular(
                    9,
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.star,
                      size: 14,
                      color:
                      AppColors
                          .orangeAccent,
                    ),

                    const SizedBox(
                      width: 4,
                    ),

                    Text(
                      rating,

                      style:
                      const TextStyle(
                        fontSize: 11,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bookmark
            Positioned(
              top: 12,
              right: 12,

              child: Container(
                width: 34,
                height: 34,

                decoration:
                BoxDecoration(
                  color:
                  Colors.black
                      .withValues(
                    alpha: 0.35,
                  ),

                  shape:
                  BoxShape.circle,

                  border:
                  Border.all(
                    color:
                    Colors.white,
                  ),
                ),

                child:
                const Icon(
                  Icons
                      .bookmark_border,
                  color:
                  Colors.white,
                  size: 19,
                ),
              ),
            ),

            // Name + Location
            Positioned(
              left: 14,
              right: 14,
              bottom: 13,

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,

                children: [
                  Text(
                    name,

                    maxLines: 1,

                    overflow:
                    TextOverflow
                        .ellipsis,

                    style:
                    const TextStyle(
                      color:
                      Colors.white,

                      fontSize: 17,

                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Row(
                    children: [
                      const Icon(
                        Icons
                            .location_on,
                        size: 13,
                        color:
                        Color(
                          0xFFFF7A45,
                        ),
                      ),

                      const SizedBox(
                        width: 3,
                      ),

                      Expanded(
                        child: Text(
                          location,

                          maxLines: 1,

                          overflow:
                          TextOverflow
                              .ellipsis,

                          style:
                          const TextStyle(
                            color:
                            Colors.white70,

                            fontSize:
                            11,
                          ),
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
    );
  }
}

// ==================================================================
// FILTER BOTTOM SHEET
// ==================================================================

class _FilterBottomSheet
    extends StatefulWidget {
  final String initialCategory;

  final RangeValues initialPriceRange;

  final String initialSort;

  final String initialRating;

  final Function(
      String,
      RangeValues,
      String,
      String,
      ) onApply;

  const _FilterBottomSheet({
    required this.initialCategory,
    required this.initialPriceRange,
    required this.initialSort,
    required this.initialRating,
    required this.onApply,
  });

  @override
  State<_FilterBottomSheet> createState() =>
      _FilterBottomSheetState();
}

class _FilterBottomSheetState
    extends State<_FilterBottomSheet> {
  late String _category;

  late RangeValues _priceRange;

  late String _sort;

  late String _rating;

  @override
  void initState() {
    super.initState();

    _category =
        widget.initialCategory;

    _priceRange =
        widget.initialPriceRange;

    _sort =
        widget.initialSort;

    _rating =
        widget.initialRating;
  }

  // ============================================================
  // FILTER SHEET
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints:
      BoxConstraints(
        maxHeight:
        MediaQuery.of(context)
            .size
            .height *
            0.82,
      ),

      decoration:
      BoxDecoration(
        color:
        Theme.of(context)
            .scaffoldBackgroundColor,

        borderRadius:
        const BorderRadius.only(
          topLeft:
          Radius.circular(32),

          topRight:
          Radius.circular(32),
        ),
      ),

      child: SafeArea(
        top: false,

        child:
        SingleChildScrollView(
          padding:
          const EdgeInsets.fromLTRB(
            24,
            18,
            24,
            25,
          ),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              // ==================================================
              // HANDLE
              // ==================================================

              Center(
                child: Container(
                  width: 40,
                  height: 4,

                  decoration:
                  BoxDecoration(
                    color:
                    const Color(
                      0xFFDADADA,
                    ),

                    borderRadius:
                    BorderRadius.circular(
                      10,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              // ==================================================
              // TITLE
              // ==================================================

              Row(
                children: [
                  GestureDetector(
                    onTap: () =>
                        Navigator.pop(
                          context,
                        ),

                    child:
                    const Icon(
                      Icons.close,
                      size: 21,
                    ),
                  ),

                  const Expanded(
                    child: Text(
                      'Sort & Filter',
                      textAlign:
                      TextAlign.center,

                      style:
                      TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 21,
                  ),
                ],
              ),

              const SizedBox(
                height: 28,
              ),

              // ==================================================
              // CATEGORIES
              // ==================================================

              const Text(
                'Categories',
                style:
                TextStyle(
                  fontSize: 13,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              SingleChildScrollView(
                scrollDirection:
                Axis.horizontal,

                child: Row(
                  children: [
                    _categoryChip(
                      'All',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _categoryChip(
                      'Package',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _categoryChip(
                      'Hotel',
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 25,
              ),

              // ==================================================
              // PRICE
              // ==================================================

              const Text(
                'Price Range',
                style:
                TextStyle(
                  fontSize: 13,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              RangeSlider(
                values:
                _priceRange,

                min: 0,

                max: 500,

                divisions: 50,

                activeColor:
                AppColors
                    .primaryBlue,

                inactiveColor:
                const Color(
                  0xFFE3F4FF,
                ),

                onChanged:
                    (values) {
                  setState(
                        () =>
                    _priceRange =
                        values,
                  );
                },
              ),

              Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,

                children: [
                  Text(
                    '\$${_priceRange.start.round()}',
                    style:
                    const TextStyle(
                      fontSize: 11,
                      color: AppColors
                          .secondaryGrey,
                    ),
                  ),

                  Text(
                    '\$${_priceRange.end.round()}',
                    style:
                    const TextStyle(
                      fontSize: 11,
                      color: AppColors
                          .secondaryGrey,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 25,
              ),

              // ==================================================
              // SORT BY
              // ==================================================

              const Text(
                'Sort By',
                style:
                TextStyle(
                  fontSize: 13,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              SingleChildScrollView(
                scrollDirection:
                Axis.horizontal,

                child: Row(
                  children: [
                    _sortChip(
                      'Popular',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _sortChip(
                      'Most Visited',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _sortChip(
                      'Trending Now',
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 25,
              ),

              // ==================================================
              // RATINGS
              // ==================================================

              const Text(
                'Ratings',
                style:
                TextStyle(
                  fontSize: 13,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              SingleChildScrollView(
                scrollDirection:
                Axis.horizontal,

                child: Row(
                  children: [
                    _ratingChip(
                      'All',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _ratingChip(
                      '5',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _ratingChip(
                      '4',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _ratingChip(
                      '3',
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    _ratingChip(
                      '2',
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              // ==================================================
              // BUTTONS
              // ==================================================

              Row(
                children: [
                  Expanded(
                    child:
                    SizedBox(
                      height: 48,

                      child:
                      OutlinedButton(
                        onPressed: () {
                          setState(
                                () {
                              _category =
                              'All';

                              _priceRange =
                              const RangeValues(
                                20,
                                200,
                              );

                              _sort =
                              'Most Visited';

                              _rating =
                              'All';
                            },
                          );
                        },

                        style:
                        OutlinedButton
                            .styleFrom(
                          side:
                          const BorderSide(
                            color:
                            AppColors
                                .primaryBlue,
                          ),

                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              25,
                            ),
                          ),
                        ),

                        child:
                        const Text(
                          'Reset',
                          style:
                          TextStyle(
                            color:
                            AppColors
                                .primaryBlue,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child:
                    SizedBox(
                      height: 48,

                      child:
                      ElevatedButton(
                        onPressed: () {
                          widget.onApply(
                            _category,
                            _priceRange,
                            _sort,
                            _rating,
                          );

                          Navigator.pop(
                            context,
                          );
                        },

                        style:
                        ElevatedButton
                            .styleFrom(
                          backgroundColor:
                          AppColors
                              .primaryBlue,

                          elevation: 0,

                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              25,
                            ),
                          ),
                        ),

                        child:
                        const Text(
                          'Apply',
                          style:
                          TextStyle(
                            color:
                            Colors.white,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CATEGORY CHIP
  // ============================================================

  Widget _categoryChip(
      String value,
      ) {
    final selected =
        _category == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _category = value;
        });
      },

      child: Container(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 8,
        ),

        decoration:
        BoxDecoration(
          color: selected
              ? AppColors
              .primaryBlue
              : Colors.white,

          borderRadius:
          BorderRadius.circular(
            18,
          ),

          border:
          Border.all(
            color: selected
                ? AppColors
                .primaryBlue
                : const Color(
              0xFFE6E6E6,
            ),
          ),
        ),

        child: Text(
          value,

          style:
          TextStyle(
            fontSize: 11,

            fontWeight:
            FontWeight.w600,

            color: selected
                ? Colors.white
                : AppColors
                .secondaryGrey,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SORT CHIP
  // ============================================================

  Widget _sortChip(
      String value,
      ) {
    final selected =
        _sort == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _sort = value;
        });
      },

      child: Container(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),

        decoration:
        BoxDecoration(
          color: selected
              ? AppColors
              .primaryBlue
              : Colors.white,

          borderRadius:
          BorderRadius.circular(
            18,
          ),

          border:
          Border.all(
            color: selected
                ? AppColors
                .primaryBlue
                : const Color(
              0xFFE6E6E6,
            ),
          ),
        ),

        child: Text(
          value,

          style:
          TextStyle(
            fontSize: 11,

            fontWeight:
            FontWeight.w600,

            color: selected
                ? Colors.white
                : AppColors
                .secondaryGrey,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RATING CHIP
  // ============================================================

  Widget _ratingChip(
      String value,
      ) {
    final selected =
        _rating == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _rating = value;
        });
      },

      child: Container(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 8,
        ),

        decoration:
        BoxDecoration(
          color: selected
              ? AppColors
              .primaryBlue
              : Colors.white,

          borderRadius:
          BorderRadius.circular(
            18,
          ),

          border:
          Border.all(
            color: selected
                ? AppColors
                .primaryBlue
                : const Color(
              0xFFE6E6E6,
            ),
          ),
        ),

        child: Row(
          mainAxisSize:
          MainAxisSize.min,

          children: [
            if (value != 'All') ...[
              Icon(
                Icons.star,
                size: 13,

                color: selected
                    ? Colors.white
                    : AppColors
                    .orangeAccent,
              ),

              const SizedBox(
                width: 3,
              ),
            ],

            Text(
              value,

              style:
              TextStyle(
                fontSize: 11,

                fontWeight:
                FontWeight.w600,

                color: selected
                    ? Colors.white
                    : AppColors
                    .secondaryGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}