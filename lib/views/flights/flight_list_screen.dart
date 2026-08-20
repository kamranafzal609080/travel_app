import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';
import 'package:travel_app/models/flight_model.dart';
import 'package:travel_app/services/flight_service.dart';
import 'search_flight_screen.dart';
import 'select_seat_screen.dart';

class FlightListScreen extends StatefulWidget {
  const FlightListScreen({super.key});

  @override
  State<FlightListScreen> createState() => _FlightListScreenState();
}

class _FlightListScreenState extends State<FlightListScreen> {
  final FlightService _flightService = FlightService();
  int selectedDateIndex = 3; 
  List<FlightModel> _flights = [];
  bool _isLoading = true;
  late List<DateTime> _displayDates;

  @override
  void initState() {
    super.initState();
    _generateDisplayDates();
    _loadFlights();
  }

  void _generateDisplayDates() {
    // Generate 7 days starting from 3 days ago to match the "center" index 3
    final now = DateTime.now();
    _displayDates = List.generate(7, (index) => now.add(Duration(days: index - 3)));
  }

  Future<void> _loadFlights() async {
    setState(() => _isLoading = true);
    final date = _displayDates[selectedDateIndex];
    final flights = await _flightService.getFlightsForDate(date);
    if (mounted) {
      setState(() {
        _flights = flights;
        _isLoading = false;
      });
    }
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
          'Flights',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchFlightScreen()),
              );
            },
            icon: Icon(Icons.search, color: Theme.of(context).colorScheme.onSurface),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildHorizontalDateSelector(),
          const SizedBox(height: 25),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Theme.of(context).colorScheme.surface 
                    : AppColors.primaryBlue,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(35),
                  topRight: Radius.circular(35),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      const Text(
                        'Sort by :',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Row(
                          children: [
                            Text('Price', style: TextStyle(color: Colors.white, fontSize: 12)),
                            Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.tune, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _isLoading ? 'Searching flights...' : '${_flights.length} flights available New York to Singapore',
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _isLoading 
                      ? const Center(child: CircularProgressIndicator(color: Colors.white))
                      : _flights.isEmpty 
                        ? const Center(
                            child: Text(
                              'No flights available for this date.\n(Even days have flights for demo)',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _flights.length,
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final flight = _flights[index];
                              return FlightTicketCard(
                                fromCode: flight.fromCode,
                                fromCity: flight.fromCity,
                                toCode: flight.toCode,
                                toCity: flight.toCity,
                                duration: flight.duration,
                                departureTime: flight.departureTime,
                                arrivalTime: flight.arrivalTime,
                                date: DateFormat('MMMM dd, yyyy').format(flight.date),
                                airlineName: flight.airlineName,
                                price: flight.price.toStringAsFixed(0),
                                cutoutColor: Theme.of(context).brightness == Brightness.dark 
                                    ? Theme.of(context).colorScheme.surface 
                                    : AppColors.primaryBlue,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SelectSeatScreen(
                                        flight: flight,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalDateSelector() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _displayDates.length,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemBuilder: (context, index) {
          bool isSelected = index == selectedDateIndex;
          final date = _displayDates[index];
          return GestureDetector(
            onTap: () {
              setState(() => selectedDateIndex = index);
              _loadFlights();
            },
            child: Container(
              width: 55,
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.successGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isSelected ? null : Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(date),
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white : AppColors.secondaryGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    DateFormat('dd').format(date),
                    style: TextStyle(
                      fontSize: 16,
                      color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
