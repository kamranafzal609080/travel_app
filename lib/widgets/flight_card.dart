import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';

class FlightCard extends StatelessWidget {
  final Map<String, dynamic> flight;

  const FlightCard({
    super.key,
    required this.flight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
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
                    _locationCode(flight['fromCode'], const Color(0xFFFFB547), true),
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
                    _locationCode(flight['toCode'], const Color(0xFF7A6AFE), false),
                  ],
                ),
                
                const SizedBox(height: 5),

                // New York --- 06h 30m --- Singapore
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      flight['fromCity'],
                      style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey),
                    ),
                    Text(
                      flight['duration'],
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkHeading,
                      ),
                    ),
                    Text(
                      flight['toCity'],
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
                      flight['departureTime'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkHeading,
                      ),
                    ),
                    Text(
                      flight['arrivalTime'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkHeading,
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
                      flight['departureDate'],
                      style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey),
                    ),
                    Text(
                      flight['arrivalDate'],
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
              _cutout(isLeft: true),
              const Expanded(child: _DashedLine()),
              _cutout(isLeft: false),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.backgroundLightBlue,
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
                  flight['airline'],
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkHeading,
                  ),
                ),
                const Spacer(),
                Text(
                  '\$${flight['price']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkHeading,
                  ),
                ),
              ],
            ),
          ),
        ],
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
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF8A8A8E), // Greyish code in Figma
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

  Widget _timeDateInfo({
    required String time,
    required String date,
    required bool isLeft,
  }) {
    return Column(
      crossAxisAlignment: isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          time,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.darkHeading,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          date,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.secondaryGrey,
          ),
        ),
      ],
    );
  }

  Widget _cutout({required bool isLeft}) {
    return Container(
      width: 10,
      height: 20,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F5), // Same as screen background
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
