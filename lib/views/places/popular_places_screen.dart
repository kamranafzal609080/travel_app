import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/place_model.dart';
import 'package:travel_app/services/travel_service.dart';
import 'package:travel_app/widgets/place_card.dart';
import 'place_details_screen.dart';

class PopularPlacesScreen extends StatefulWidget {
  const PopularPlacesScreen({super.key});

  @override
  State<PopularPlacesScreen> createState() => _PopularPlacesScreenState();
}

class _PopularPlacesScreenState extends State<PopularPlacesScreen> {
  String selectedFilter = 'Most visited';
  final TravelService _travelService = TravelService();
  List<PlaceModel> _allPlaces = [];
  List<PlaceModel> _filteredPlaces = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final places = await _travelService.getPlaces();
      if (mounted) {
        setState(() {
          _allPlaces = places;
          _filteredPlaces = List.from(_allPlaces);
          _applyFilter();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load places: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilter() {
    setState(() {
      if (selectedFilter == 'Most visited') {
        _filteredPlaces.sort((a, b) => b.visits.compareTo(a.visits));
      } else if (selectedFilter == 'Trending Now') {
        _filteredPlaces.sort((a, b) => b.trendingScore.compareTo(a.trendingScore));
      } else if (selectedFilter == 'Highest Review') {
        _filteredPlaces.sort((a, b) => b.rating.compareTo(a.rating));
      } else if (selectedFilter == 'Lowest Review') {
        _filteredPlaces.sort((a, b) => a.rating.compareTo(b.rating));
      }
    });
  }

  void _showFilterMenu() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              alignment: const Alignment(0.85, -0.75),
              insetPadding: const EdgeInsets.all(20),
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: SizedBox(
                width: 170,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _filterOption('Most visited', setDialogState, dialogContext),
                      _filterOption('Trending Now', setDialogState, dialogContext),
                      _filterOption('Highest Review', setDialogState, dialogContext),
                      _filterOption('Lowest Review', setDialogState, dialogContext),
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

  Widget _filterOption(String title, StateSetter setDialogState, BuildContext dialogContext) {
    bool isSelected = selectedFilter == title;
    return InkWell(
      onTap: () {
        setDialogState(() {
          selectedFilter = title;
        });
        setState(() {
          selectedFilter = title;
          _applyFilter();
        });
        Navigator.pop(dialogContext);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primaryBlue : const Color(0xFFD1D5DB),
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.secondaryGrey,
              ),
            ),
          ],
        ),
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
          'Popular Places',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showFilterMenu,
            icon: const Icon(Icons.tune_rounded, color: AppColors.primaryBlue),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 10, 24, 15),
                      child: Text(
                        'Result found (${_filteredPlaces.length})',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.secondaryGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _filteredPlaces.isEmpty
                          ? const Center(child: Text('No places found'))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              itemCount: _filteredPlaces.length,
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final place = _filteredPlaces[index];
                                return PlaceCard(
                                  image: place.image,
                                  title: place.title,
                                  location: place.location,
                                  rating: place.rating.toStringAsFixed(1),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PlaceDetailsScreen(
                                          place: place,
                                        ),
                                      ),
                                    );
                                  },
                                  onBookmark: () {
                                    // Bookmark logic
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
