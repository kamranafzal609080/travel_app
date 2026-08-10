import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'package:travel_app/widgets/barcode_widget.dart';

class TripBoardingPassScreen extends StatelessWidget {
  const TripBoardingPassScreen({super.key});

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
          'Boarding Pass',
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
          children: [
            const SizedBox(height: 15),
            // Boarding Pass Card Container with Blue Border
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? const Color(0xFF1E1E1E) : const Color(0xFFEAF7FF),
                borderRadius: BorderRadius.circular(35),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    // Passenger Info Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 25,
                            backgroundColor: Color(0xFFF3FAFF),
                            child: Icon(Icons.person, color: AppColors.primaryBlue),
                          ),
                          const SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MD Rafi Islam',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Passenger',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.secondaryGrey,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Image.network(
                            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c5/American_Airlines_logo_2013.svg/1200px-American_Airlines_logo_2013.svg.png',
                            width: 38,
                            errorBuilder: (_, __, ___) => const Icon(Icons.airplanemode_active, color: AppColors.primaryBlue),
                          ),
                        ],
                      ),
                    ),

                    // Dashed Line with Cutouts
                    _buildTicketDivider(context),

                    // Flight Info Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(25, 25, 25, 30),
                      child: Column(
                        children: [
                          // NYC --- SIN
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildLocationCode('NYC', const Color(0xFFFFB547)),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Row(
                                    children: [
                                      const Expanded(child: _DashedLine()),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 8),
                                        child: Icon(
                                          Icons.airplanemode_active,
                                          color: AppColors.primaryBlue,
                                          size: 20,
                                        ),
                                      ),
                                      const Expanded(child: _DashedLine()),
                                    ],
                                  ),
                                ),
                              ),
                              _buildLocationCode('SIN', const Color(0xFF7A6AFE)),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'New York',
                                style: TextStyle(fontSize: 12, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                              ),
                              Text(
                                '06h 30m',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              const Text(
                                'Singapore',
                                style: TextStyle(fontSize: 12, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const SizedBox(height: 35),
                          // Times
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '19:00',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              Text(
                                '01:30',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'June 07, 2023',
                                style: TextStyle(fontSize: 11, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                              ),
                              Text(
                                'June 08, 2023',
                                style: TextStyle(fontSize: 11, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const SizedBox(height: 45),
                          // Grid of details
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildDetailItem('Gate', 'B2', context),
                              _buildDetailItem('Seat', 'A1, A2', context),
                              _buildDetailItem('Flight No', 'RD8CV', context),
                              _buildDetailItem('Class', 'RD8CV', context),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Dashed Line with Cutouts
                    _buildTicketDivider(context),

                    // Barcode Section
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 30, 24, 35),
                      child: Column(
                        children: [
                          Text(
                            'Scan this barcode!',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 20),
                          BarcodeWidget(
                            data: "MDRAFIISLAM320",
                            height: 70,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            PrimaryButton(
              text: 'Download Ticket',
              onPressed: () {},
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFECEC),
                  foregroundColor: const Color(0xFFFF5E5E),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: const Text(
                  'Cancel This Flight',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCode(String code, Color color) {
    return Row(
      children: [
        if (code == 'SIN') ...[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          code,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        if (code == 'NYC') ...[
          const SizedBox(width: 8),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailItem(String label, String value, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildTicketDivider(BuildContext context) {
    final cutoutColor = Theme.of(context).brightness == Brightness.dark 
        ? const Color(0xFF1E1E1E) : const Color(0xFFEAF7FF);
    return Stack(
      alignment: Alignment.center,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: _DashedLine(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 14,
              height: 28,
              decoration: BoxDecoration(
                color: cutoutColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
              ),
            ),
            Container(
              width: 14,
              height: 28,
              decoration: BoxDecoration(
                color: cutoutColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 4.0;
        const dashSpace = 3.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return const SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.greyBorder),
              ),
            );
          }),
        );
      },
    );
  }
}
