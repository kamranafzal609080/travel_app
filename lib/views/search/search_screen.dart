import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/hotel_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<String> _recentSearches = [
    'Imperial Hotel',
    'Hotel radission blue',
    'Alishan resort center',
    'Mangrove resort',
    'Singapore places',
  ];

  // Mock data for results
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
  ];

  List<Map<String, dynamic>> _filteredResults = [];
  bool _isSearching = false;

  // Filter states
  String _selectedCategory = 'All';
  RangeValues _priceRange = const RangeValues(20, 200);
  String _selectedSort = 'Most Visited';
  String _selectedRating = 'All';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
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

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    _filteredResults = _allData.where((item) {
      final matchesQuery = item['name'].toLowerCase().contains(query) ||
          item['location'].toLowerCase().contains(query);
      
      final matchesCategory = _selectedCategory == 'All' || item['category'] == _selectedCategory;
      
      final price = double.tryParse(item['price'].toString()) ?? 0;
      final matchesPrice = price >= _priceRange.start && price <= _priceRange.end;
      
      final matchesRating = _selectedRating == 'All' || item['rating'].startsWith(_selectedRating);

      return matchesQuery && matchesCategory && matchesPrice && matchesRating;
    }).toList();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterBottomSheet(
        initialCategory: _selectedCategory,
        initialPriceRange: _priceRange,
        initialSort: _selectedSort,
        initialRating: _selectedRating,
        onApply: (category, priceRange, sort, rating) {
          setState(() {
            _selectedCategory = category;
            _priceRange = priceRange;
            _selectedSort = sort;
            _selectedRating = rating;
            _applyFilters();
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Search',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      autofocus: true,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: AppColors.secondaryGrey, size: 20),
                        hintText: 'Search hotels, packages...',
                        hintStyle: TextStyle(color: AppColors.secondaryGrey, fontSize: 13),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _showFilterSheet,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB547),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (!_isSearching) {
      return _buildRecentSearches();
    }

    if (_filteredResults.isEmpty) {
      return _buildNoResults();
    }

    return _buildResultsList();
  }

  Widget _buildRecentSearches() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _recentSearches = []),
                child: const Text(
                  'Clear All',
                  style: TextStyle(color: AppColors.primaryBlue, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: _recentSearches.length,
              itemBuilder: (context, index) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history, color: AppColors.secondaryGrey, size: 20),
                  title: Text(
                    _recentSearches[index],
                    style: const TextStyle(fontSize: 14, color: Color(0xFF697277)),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 16, color: AppColors.secondaryGrey),
                    onPressed: () => setState(() => _recentSearches.removeAt(index)),
                  ),
                  onTap: () {
                    _searchController.text = _recentSearches[index];
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Results for "${_searchController.text}"',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkHeading),
                ),
                const Text(
                  '0 found',
                  style: TextStyle(fontSize: 12, color: AppColors.secondaryGrey),
                ),
              ],
            ),
            const SizedBox(height: 80),
            Container(
              padding: const EdgeInsets.all(30),
              decoration: const BoxDecoration(
                color: Color(0xFFF3FAFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.search_off_rounded, size: 100, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 30),
            const Text(
              'Not Found',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.darkHeading),
            ),
            const SizedBox(height: 15),
            const Text(
              'Sorry, the keyword you entered cannot be found. Please check again or search with another keyword.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.secondaryGrey, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Results for "${_searchController.text}"',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkHeading),
              ),
              Text(
                '${_filteredResults.length} found',
                style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredResults.length,
              itemBuilder: (context, index) {
                final hotel = _filteredResults[index];
                return HotelCard(
                  image: hotel['image'],
                  hotelName: hotel['name'],
                  price: hotel['price'],
                  rating: hotel['rating'],
                  onTap: () {},
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBottomSheet extends StatefulWidget {
  final String initialCategory;
  final RangeValues initialPriceRange;
  final String initialSort;
  final String initialRating;
  final Function(String, RangeValues, String, String) onApply;

  const _FilterBottomSheet({
    required this.initialCategory,
    required this.initialPriceRange,
    required this.initialSort,
    required this.initialRating,
    required this.onApply,
  });

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late String _category;
  late RangeValues _priceRange;
  late String _sort;
  late String _rating;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _priceRange = widget.initialPriceRange;
    _sort = widget.initialSort;
    _rating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(35), topRight: Radius.circular(35)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: const Color(0xFFE8E8E8), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE8E8E8)), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.close, size: 16),
                ),
              ),
              Expanded(
                child: Text('Sort & Filter', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
              ),
              const SizedBox(width: 32),
            ],
          ),
          const SizedBox(height: 30),
          Text('Categories', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 15),
          Row(
            children: [
              _filterChip('All', _category == 'All', (val) => setState(() => _category = val)),
              const SizedBox(width: 10),
              _filterChip('Package', _category == 'Package', (val) => setState(() => _category = val)),
              const SizedBox(width: 10),
              _filterChip('Hotel', _category == 'Hotel', (val) => setState(() => _category = val)),
            ],
          ),
          const SizedBox(height: 30),
          Text('Price Range', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 10),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 500,
            divisions: 50,
            activeColor: AppColors.primaryBlue,
            inactiveColor: const Color(0xFFEAF7FF),
            labels: RangeLabels('\$${_priceRange.start.round()}', '\$${_priceRange.end.round()}'),
            onChanged: (values) => setState(() => _priceRange = values),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('\$${_priceRange.start.round()}', style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey)),
              Text('\$${_priceRange.end.round()}', style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey)),
            ],
          ),
          const SizedBox(height: 30),
          Text('Sort By', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('Popular', _sort == 'Popular', (val) => setState(() => _sort = val)),
                const SizedBox(width: 10),
                _filterChip('Most Visited', _sort == 'Most Visited', (val) => setState(() => _sort = val)),
                const SizedBox(width: 10),
                _filterChip('Trending Now', _sort == 'Trending Now', (val) => setState(() => _sort = val)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Text('Ratings', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ratingChip('All', _rating == 'All'),
              _ratingChip('5', _rating == '5'),
              _ratingChip('4', _rating == '4'),
              _ratingChip('3', _rating == '3'),
              _ratingChip('2', _rating == '2'),
            ],
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _category = 'All';
                        _priceRange = const RangeValues(20, 200);
                        _sort = 'Most Visited';
                        _rating = 'All';
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryBlue),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    child: const Text('Reset', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(_category, _priceRange, _sort, _rating);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    child: const Text('Apply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool isSelected, Function(String) onTap) {
    return GestureDetector(
      onTap: () => onTap(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primaryBlue : Theme.of(context).dividerColor),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : AppColors.secondaryGrey, fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _ratingChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _rating = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primaryBlue : Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            if (label != 'All') ...[
              const Icon(Icons.star, size: 14, color: AppColors.orangeAccent),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(color: isSelected ? Colors.white : AppColors.secondaryGrey, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
