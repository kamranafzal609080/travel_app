import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'select_flight_screen.dart';

class SearchFlightScreen extends StatefulWidget {
  const SearchFlightScreen({super.key});

  @override
  State<SearchFlightScreen> createState() => _SearchFlightScreenState();
}

class _SearchFlightScreenState extends State<SearchFlightScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String selectedClass = 'Economy';
  int persons = 2;
  DateTime departureDate = DateTime.now().add(const Duration(days: 1));
  DateTime returnDate = DateTime.now().add(const Duration(days: 8));

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isDeparture) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDeparture ? departureDate : returnDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isDeparture) {
          departureDate = picked;
          if (departureDate.isAfter(returnDate)) {
            returnDate = departureDate.add(const Duration(days: 7));
          }
        } else {
          returnDate = picked;
        }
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
          'Search Flight',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            // TABS
            TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).colorScheme.onSurface,
              unselectedLabelColor: AppColors.secondaryGrey,
              indicatorColor: AppColors.primaryBlue,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: Colors.transparent,
              labelPadding: EdgeInsets.zero,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: const [
                Tab(text: 'Round Trip'),
                Tab(text: 'One Way'),
                Tab(text: 'Multicity'),
              ],
            ),
            const SizedBox(height: 35),
            
            // FROM & TO with Swap Icon
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    _buildInputField('From (Location)', 'New York, United America'),
                    const SizedBox(height: 15),
                    _buildInputField('To (Destination)', 'East Evritania, Singapore'),
                  ],
                ),
                Positioned(
                  right: 30,
                  top: 50,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: Theme.of(context).dividerColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: const Icon(Icons.swap_vert_rounded, color: AppColors.primaryBlue, size: 24),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 25),
            
            // DEPARTURE & RETURN
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    'Departure', 
                    DateFormat('dd MMMM, yyyy').format(departureDate),
                    onTap: () => _selectDate(context, true),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildInputField(
                    'Return', 
                    DateFormat('dd MMMM, yyyy').format(returnDate),
                    onTap: () => _selectDate(context, false),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // CLASS
            const Text(
              'Class :',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFB0B0B0)),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _buildRadioButton('Economy'),
                _buildRadioButton('Business'),
                _buildRadioButton('Elite'),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // PERSON
            const Text(
              'Person :',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFB0B0B0)),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${persons.toString().padLeft(2, '0')} Persons',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? const Color(0xFF2C2C2C) : const Color(0xFFF8F9FB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _counterButton(Icons.remove, () {
                        if (persons > 1) setState(() => persons--);
                      }),
                      const SizedBox(width: 10),
                      Text(
                        persons.toString().padLeft(2, '0'),
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Theme.of(context).colorScheme.onSurface),
                      ),
                      const SizedBox(width: 10),
                      _counterButton(Icons.add, () {
                        setState(() => persons++);
                      }),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // INFO NOTE
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8E8E8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.info, size: 12, color: Color(0xFF707070)),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Every person you add it will be \$520',
                  style: TextStyle(fontSize: 11, color: Color(0xFF808080), fontWeight: FontWeight.w500),
                ),
              ],
            ),
            
            const SizedBox(height: 60),
            PrimaryButton(
              text: 'Search Flights',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SelectFlightScreen(
                      fromCity: 'New York',
                      toCity: 'Singapore',
                      selectedDate: departureDate,
                      passengerCount: persons,
                      flightClass: selectedClass,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, String value, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15, bottom: 8),
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFB0B0B0)),
            ),
          ),
          Container(
            height: 60,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioButton(String value) {
    bool isSelected = selectedClass == value;
    return GestureDetector(
      onTap: () => setState(() => selectedClass = value),
      child: Padding(
        padding: const EdgeInsets.only(right: 25),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primaryBlue : const Color(0xFFD1D5DB),
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Theme.of(context).colorScheme.onSurface : const Color(0xFFB0B0B0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Icon(icon, size: 16, color: const Color(0xFF707070)),
      ),
    );
  }
}
