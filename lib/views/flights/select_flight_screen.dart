import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';
import 'package:travel_app/models/flight_model.dart';
import 'package:travel_app/services/flight_service.dart';
import 'select_seat_screen.dart';

class SelectFlightScreen extends StatefulWidget {
  final String fromCity;
  final String toCity;
  final DateTime selectedDate;
  final int passengerCount;
  final String flightClass;

  const SelectFlightScreen({
    super.key,
    required this.fromCity,
    required this.toCity,
    required this.selectedDate,
    this.passengerCount = 1,
    this.flightClass = 'Economy',
  });

  @override
  State<SelectFlightScreen> createState() => _SelectFlightScreenState();
}

class _SelectFlightScreenState extends State<SelectFlightScreen> {
  final FlightService _flightService = FlightService();
  List<FlightModel> _flights = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFlights();
  }

  Future<void> _loadFlights() async {
    final flights = await _flightService.getFlightsForDate(widget.selectedDate);
    // Filter by city as well (demo logic)
    final filtered = flights.where((f) => 
      f.fromCity.toLowerCase().contains(widget.fromCity.toLowerCase()) && 
      f.toCity.toLowerCase().contains(widget.toCity.toLowerCase())
    ).toList();

    if (mounted) {
      setState(() {
        _flights = filtered;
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
          'Select Flight',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _flights.isEmpty 
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.flight_takeoff, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No flights available for this date.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try an even day of the month for demo.',
                    style: TextStyle(color: Colors.grey.withValues(alpha: 0.7), fontSize: 12),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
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
                  cutoutColor: Theme.of(context).scaffoldBackgroundColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SelectSeatScreen(flight: flight),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
