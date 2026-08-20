import 'package:flutter/material.dart';
import 'package:travel_app/models/place_model.dart';
import 'package:travel_app/models/flight_model.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';
import '../flights/select_seat_screen.dart';

class SelectFlightScreen extends StatelessWidget {
  final PlaceModel? place;
  const SelectFlightScreen({super.key, this.place});

  final List<Map<String, dynamic>> _flightsData = const [
    {
      'id': 'f1',
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 30m',
      'departureTime': '19:00',
      'arrivalTime': '01:30',
      'date': '2023-06-07',
      'airlineName': 'American Airlines',
      'price': 160.0,
    },
    {
      'id': 'f2',
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '07h 00m',
      'departureTime': '19:00',
      'arrivalTime': '02:00',
      'date': '2023-06-07',
      'airlineName': 'Lufthansa Airlines',
      'price': 150.0,
    },
    {
      'id': 'f3',
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 00m',
      'departureTime': '19:00',
      'arrivalTime': '01:00',
      'date': '2023-06-07',
      'airlineName': 'American Airlines',
      'price': 160.0,
    },
  ];

  @override
  Widget build(BuildContext context) {
    String toCity = place?.title.split(',').first ?? 'Singapore';
    String toCode = toCity.substring(0, 3).toUpperCase();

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
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        itemCount: _flightsData.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final data = _flightsData[index];
          // Use place data to make it look dynamic
          final fromCity = 'New York';
          final fromCode = 'NYC';
          
          return FlightTicketCard(
            fromCode: fromCode,
            fromCity: fromCity,
            toCode: toCode,
            toCity: toCity,
            duration: data['duration']!,
            departureTime: data['departureTime']!,
            arrivalTime: data['arrivalTime']!,
            date: 'June 07, 2023',
            airlineName: data['airlineName']!,
            price: data['price']!.toStringAsFixed(0),
            cutoutColor: Theme.of(context).scaffoldBackgroundColor,
            onTap: () {
              final flight = FlightModel(
                id: data['id'],
                fromCity: fromCity,
                fromCode: fromCode,
                toCity: toCity,
                toCode: toCode,
                airlineName: data['airlineName'],
                airlineLogo: 'assets/icons/flight.png',
                duration: data['duration'],
                departureTime: data['departureTime'],
                arrivalTime: data['arrivalTime'],
                price: data['price'],
                date: DateTime.parse(data['date']),
              );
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
