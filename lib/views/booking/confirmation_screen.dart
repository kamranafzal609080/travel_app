import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'payment_screen.dart';

class ConfirmationScreen extends StatefulWidget {
  final String title;
  final String categoryTitle;
  final List<Map<String, dynamic>> items;
  final int initialPersons;
  final double pricePerPerson;
  final Widget? nextScreen;

  const ConfirmationScreen({
    super.key,
    this.title = 'Confirmation',
    this.categoryTitle = 'Your Trip',
    this.items = const [],
    this.initialPersons = 2,
    this.pricePerPerson = 520,
    this.nextScreen,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  late int persons;

  @override
  void initState() {
    super.initState();
    persons = widget.initialPersons;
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
            const SizedBox(height: 20),
            Text(
              widget.categoryTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 25),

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
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.info, size: 14, color: AppColors.secondaryGrey),
                const SizedBox(width: 5),
                Text(
                  'Every person you add it will be \$${widget.pricePerPerson.toInt()}',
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
                  '\$${(persons * widget.pricePerPerson).toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            PrimaryButton(
              text: 'Continue',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => widget.nextScreen ?? const PaymentScreen(),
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

  Widget _buildInfoSection({
    required String label,
    required String value,
    bool showEdit = false,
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
            onTap: () {},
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
}
