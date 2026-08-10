import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';
import 'search_flight_screen.dart';

class FlightListScreen extends StatefulWidget {
  const FlightListScreen({super.key});

  @override
  State<FlightListScreen> createState() => _FlightListScreenState();
}

class _FlightListScreenState extends State<FlightListScreen> {
  int selectedDateIndex = 3; // Saturday 22 selected as per Figma

  final List<Map<String, String>> flights = [
    {
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '06h 30m',
      'departureTime': '19:00',
      'arrivalTime': '01:30',
      'date': 'August 25, 2023',
      'airlineName': 'American Airlines',
      'price': '160',
    },
    {
      'fromCode': 'NYC',
      'fromCity': 'New York',
      'toCode': 'SIN',
      'toCity': 'Singapore',
      'duration': '07h 00m',
      'departureTime': '19:00',
      'arrivalTime': '02:00',
      'date': 'August 25, 2023',
      'airlineName': 'Lufthansa Airlines',
      'price': '150',
    },
  ];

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
            onPressed: () {},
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
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '12 flights available New York to Singapore',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: flights.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        final flight = flights[index];
                        return FlightTicketCard(
                          fromCode: flight['fromCode']!,
                          fromCity: flight['fromCity']!,
                          toCode: flight['toCode']!,
                          toCity: flight['toCity']!,
                          duration: flight['duration']!,
                          departureTime: flight['departureTime']!,
                          arrivalTime: flight['arrivalTime']!,
                          date: flight['date']!,
                          airlineName: flight['airlineName']!,
                          price: flight['price']!,
                          cutoutColor: Theme.of(context).brightness == Brightness.dark 
                              ? Theme.of(context).colorScheme.surface 
                              : AppColors.primaryBlue,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const SearchFlightScreen()),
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
    final List<Map<String, String>> dates = [
      {'day': 'Wed', 'date': '19'},
      {'day': 'Tue', 'date': '20'},
      {'day': 'Fri', 'date': '21'},
      {'day': 'Sat', 'date': '22'},
      {'day': 'Sun', 'date': '23'},
      {'day': 'Mon', 'date': '24'},
      {'day': 'Tue', 'date': '25'},
    ];

    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemBuilder: (context, index) {
          bool isSelected = index == selectedDateIndex;
          return GestureDetector(
            onTap: () => setState(() => selectedDateIndex = index),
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
                    dates[index]['day']!,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white : AppColors.secondaryGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    dates[index]['date']!,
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
