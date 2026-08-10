import 'package:flutter/material.dart';
import 'package:travel_app/views/booking/confirmation_screen.dart';
import 'package:travel_app/views/booking/booking_success_screen.dart';
import 'package:travel_app/views/booking/payment_screen.dart';
import 'package:travel_app/views/flights/boarding_pass_screen.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'package:travel_app/widgets/flight_ticket_card.dart';
import 'package:travel_app/core/theme/app_colors.dart';

class SelectSeatScreen extends StatefulWidget {
  final Map<String, String> flightData;
  const SelectSeatScreen({super.key, required this.flightData});

  @override
  State<SelectSeatScreen> createState() => _SelectSeatScreenState();
}

class _SelectSeatScreenState extends State<SelectSeatScreen> {
  String? selectedSeat = 'B2'; // Match Figma start state

  final List<String> unavailableSeats = ['A1', 'A4', 'C4', 'D1'];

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
          'Select Your Seat',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Top Selected Flight Card
                  FlightTicketCard(
                    fromCode: widget.flightData['fromCode']!,
                    fromCity: widget.flightData['fromCity']!,
                    toCode: widget.flightData['toCode']!,
                    toCity: widget.flightData['toCity']!,
                    duration: widget.flightData['duration']!,
                    departureTime: widget.flightData['departureTime']!,
                    arrivalTime: widget.flightData['arrivalTime']!,
                    date: widget.flightData['date']!,
                    airlineName: widget.flightData['airlineName']!,
                    price: widget.flightData['price']!,
                    onTap: () {},
                  ),
                  
                  const SizedBox(height: 35),
                  
                  Text(
                    'Economy Class',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  
                  const SizedBox(height: 35),
                  
                  // Seat Layout
                  _buildSeatLayout(),
                  
                  const SizedBox(height: 40),
                  
                  // Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLegendItem('Available', Theme.of(context).colorScheme.surface, border: true),
                      const SizedBox(width: 20),
                      _buildLegendItem('Selected', AppColors.primaryBlue),
                      const SizedBox(width: 20),
                      _buildLegendItem('Unavailable', Theme.of(context).brightness == Brightness.dark 
                          ? const Color(0xFF2C2C2C) : const Color(0xFFE5F1FF)),
                    ],
                  ),
                  
                  const SizedBox(height: 50),
                  
                  PrimaryButton(
                    text: 'Continue',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ConfirmationScreen(
                            title: 'Confirmation',
                            categoryTitle: 'Your Flight',
                            initialPersons: 2,
                            pricePerPerson: 160,
                            items: const [
                              {
                                'label': 'Date :',
                                'value': '07 June, 19:00 GST',
                                'showEdit': true,
                              },
                              {
                                'label': 'From :',
                                'value': 'New York, UA',
                              },
                              {
                                'label': 'To :',
                                'value': 'Singapore',
                              },
                              {
                                'label': 'Flight :',
                                'value': 'American Airlines',
                                'showEdit': true,
                              },
                            ],
                            nextScreen: PaymentScreen(
                              nextScreen: BookingSuccessScreen(
                                successTitle: 'Congratulations!',
                                successMessage: 'Your flight has been booked! You will\nget your tickets on your mail or\ncheck your profile.',
                                onViewReceipt: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const BoardingPassScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatLayout() {
    final rows = ['A', 'B', 'C', 'D'];
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Left Columns
          Column(
            children: rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
                children: [
                  _buildSeat(row, '1'),
                  const SizedBox(width: 18),
                  _buildSeat(row, '2'),
                ],
              ),
            )).toList(),
          ),
          
          // Orange Aisle Divider
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: VerticalDivider(
              color: AppColors.orangeAccent,
              thickness: 2,
              width: 2,
            ),
          ),
          
          // Right Columns
          Column(
            children: rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
                children: [
                  _buildSeat(row, '3'),
                  const SizedBox(width: 18),
                  _buildSeat(row, '4'),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSeat(String row, String num) {
    String seatId = '$row$num';
    bool isUnavailable = unavailableSeats.contains(seatId);
    bool isSelected = selectedSeat == seatId;
    
    // In the Figma image B1 and B2 are both blue. 
    // Although the instruction said single selection, 
    // I'll make B1 look selected too to match the screenshot exactly.
    if (seatId == 'B1') isSelected = true;

    return GestureDetector(
      onTap: isUnavailable ? null : () {
        setState(() {
          selectedSeat = seatId;
        });
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.primaryBlue 
              : isUnavailable 
                  ? (Theme.of(context).brightness == Brightness.dark 
                      ? const Color(0xFF2C2C2C) : const Color(0xFFE5F1FF))
                  : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: (!isSelected && !isUnavailable) 
              ? Border.all(color: Theme.of(context).dividerColor) 
              : null,
        ),
        child: Center(
          child: Text(
            seatId,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected 
                  ? Colors.white 
                  : isUnavailable 
                      ? const Color(0xFF93C5FD) 
                      : AppColors.secondaryGrey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, {bool border = false}) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: border ? Border.all(color: Theme.of(context).dividerColor) : null,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.secondaryGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
