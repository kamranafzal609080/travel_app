import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/models/flight_model.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'payment_screen.dart';
import '../flights/flight_success_screen.dart';

class ConfirmationScreen extends StatefulWidget {
  final PackageModel? package;
  final FlightModel? flight;
  final String? seat;
  final DateTime? startDate;
  final DateTime? endDate;
  final int initialPersons;
  final String title;
  final String categoryTitle;
  final List<Map<String, dynamic>> items;
  final double? pricePerPerson; // Renamed back from priceOverride
  final Widget? nextScreen;

  const ConfirmationScreen({
    super.key,
    this.package,
    this.flight,
    this.seat,
    this.startDate,
    this.endDate,
    this.initialPersons = 2,
    this.title = 'Confirmation',
    this.categoryTitle = 'Your Trip',
    this.items = const [],
    this.pricePerPerson,
    this.nextScreen,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  late int persons;
  late double _price;

  @override
  void initState() {
    super.initState();
    persons = widget.initialPersons;
    _price = widget.pricePerPerson ?? widget.package?.price ?? 0.0;
  }

  int get duration {
    if (widget.startDate != null && widget.endDate != null) {
      return widget.endDate!.difference(widget.startDate!).inDays + 1;
    }
    return 0;
  }

  double get totalAmount {
    // If it's a package, usually it's per person or per night.
    // Based on PackageModel, priceUnit is "Night" or "Person".
    // For this demo flow, let's assume price * persons.
    // If it's per night, it would be price * duration * persons.
    // However, the UI Kit usually shows a simple total. 
    // We'll follow the "Every person you add it will be $X" logic from existing code.
    return persons * _price;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.package == null && widget.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Booking information is missing.')),
      );
    }

    final dateRangeStr = widget.startDate != null && widget.endDate != null
        ? '${DateFormat('dd MMM').format(widget.startDate!)} - ${DateFormat('dd MMM, yyyy').format(widget.endDate!)}'
        : 'Not selected';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: _circleButton(
            icon: Icons.arrow_back,
            onTap: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          widget.title,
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
            const SizedBox(height: 30),
            Text(
              widget.categoryTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 25),

            // If we have a package, show its specific details
            if (widget.package != null) ...[
              _buildInfoSection(
                label: 'Date :',
                value: dateRangeStr,
                showEdit: true,
                onEdit: () => Navigator.pop(context, persons),
              ),
              const SizedBox(height: 25),
              _buildInfoSection(
                label: 'Duration :',
                value: '$duration Days',
              ),
              const SizedBox(height: 25),
              _buildInfoSection(
                label: 'Place :',
                value: widget.package!.location,
              ),
              const SizedBox(height: 25),
              _buildInfoSection(
                label: 'Hotel :',
                value: widget.package!.title,
                showEdit: true,
              ),
              const SizedBox(height: 25),
              if (widget.package!.included.isNotEmpty) ...[
                _buildInfoSection(
                  label: 'Arrangements :',
                  value: widget.package!.included.map((e) => e[0].toUpperCase() + e.substring(1)).join(', '),
                  showEdit: true,
                ),
                const SizedBox(height: 25),
              ],
            ] else ...[
              // Fallback to items list if no package provided
              ...widget.items.map((item) => Column(
                children: [
                  _buildInfoSection(
                    label: item['label'] ?? '',
                    value: item['value'] ?? '',
                    showEdit: item['showEdit'] ?? false,
                  ),
                  const SizedBox(height: 25),
                ],
              )),
            ],

            // Person counter section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Person :',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryGrey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${persons.toString().padLeft(2, '0')} Persons',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? const Color(0xFF2C2C2C) : const Color(0xFFF8F9FB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      _counterButton(Icons.remove, () {
                        if (persons > 1) setState(() => persons--);
                      }),
                      Text(
                        persons.toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      _counterButton(Icons.add, () {
                        setState(() => persons++);
                      }),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.info, size: 14, color: AppColors.secondaryGrey),
                const SizedBox(width: 5),
                Text(
                  'Every person you add it will be \$${_price.toInt()}',
                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey),
                ),
              ],
            ),

            const SizedBox(height: 40),
            const Divider(color: AppColors.greyBorder),
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total :',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.secondaryGrey,
                  ),
                ),
                Text(
                  '\$${totalAmount.toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50),

            PrimaryButton(
              text: 'Continue',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        widget.nextScreen ??
                        PaymentScreen(
                          package: widget.package,
                          flight: widget.flight,
                          seat: widget.seat,
                          startDate: widget.startDate,
                          endDate: widget.endDate,
                          duration: duration,
                          guests: persons,
                          totalAmount: totalAmount,
                          nextScreen: widget.flight != null 
                              ? FlightSuccessScreen(flight: widget.flight!, seat: widget.seat ?? 'B2') 
                              : null,
                        ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection({
    required String label,
    required String value,
    bool showEdit = false,
    VoidCallback? onEdit,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.secondaryGrey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        if (showEdit)
          GestureDetector(
            onTap: onEdit ?? () {
              // Optionally navigate back to Availability or show a date picker
            },
            child: const Text(
              'Edit',
              style: TextStyle(
                color: Color(0xFFFF5E5E),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      constraints: const BoxConstraints(),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
