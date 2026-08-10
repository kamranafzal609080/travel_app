import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';

class FlightTicketCard extends StatelessWidget {
  final String fromCode;
  final String fromCity;
  final String toCode;
  final String toCity;
  final String duration;
  final String departureTime;
  final String arrivalTime;
  final String date;
  final String? arrivalDate;
  final String airlineName;
  final String price;
  final Color? cutoutColor;
  final VoidCallback onTap;

  const FlightTicketCard({
    super.key,
    required this.fromCode,
    required this.fromCity,
    required this.toCode,
    required this.toCity,
    required this.duration,
    required this.departureTime,
    required this.arrivalTime,
    required this.date,
    this.arrivalDate,
    required this.airlineName,
    required this.price,
    this.cutoutColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // NYC --- Plane --- SIN
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _locationCode(fromCode, const Color(0xFFFFB547), true),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            children: [
                              Expanded(child: _DashedLine()),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Icon(
                                  Icons.airplanemode_active,
                                  color: AppColors.primaryBlue,
                                  size: 18,
                                ),
                              ),
                              Expanded(child: _DashedLine()),
                            ],
                          ),
                        ),
                      ),
                      _locationCode(toCode, const Color(0xFF7A6AFE), false),
                    ],
                  ),
                  
                  const SizedBox(height: 5),

                  // New York --- 06h 30m --- Singapore
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        fromCity,
                        style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey),
                      ),
                      Text(
                        duration,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        toCity,
                        style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 19:00 --- 01:30
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        departureTime,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        arrivalTime,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  // Date row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        date,
                        style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey),
                      ),
                      Text(
                        arrivalDate ?? date,
                        style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Divider with side cutouts
            Row(
              children: [
                _cutout(isLeft: true, context: context),
                const Expanded(child: _DashedLine()),
                _cutout(isLeft: false, context: context),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? const Color(0xFF2C2C2C) : AppColors.backgroundLightBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.airplanemode_active_outlined,
                        size: 18,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    airlineName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '\$$price',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationCode(String code, Color dotColor, bool isLeft) {
    return Row(
      children: [
        if (!isLeft) ...[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          code,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: dotColor,
          ),
        ),
        if (isLeft) ...[
          const SizedBox(width: 6),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
        ],
      ],
    );
  }

  Widget _cutout({required bool isLeft, required BuildContext context}) {
    return Container(
      width: 10,
      height: 20,
      decoration: BoxDecoration(
        color: cutoutColor ?? Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.only(
          topRight: isLeft ? const Radius.circular(10) : Radius.zero,
          bottomRight: isLeft ? const Radius.circular(10) : Radius.zero,
          topLeft: !isLeft ? const Radius.circular(10) : Radius.zero,
          bottomLeft: !isLeft ? const Radius.circular(10) : Radius.zero,
        ),
      ),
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
