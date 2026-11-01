import 'package:flutter/material.dart';

import '../shimmer.dart';
import 'skeleton_list.dart';

/// Loading skeleton for an itinerary day page.
class SkeletonItineraryDay extends StatelessWidget {
  const SkeletonItineraryDay({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 220, height: 24),
                const SizedBox(height: 20),
                SizedBox(
                  height: constraints.maxHeight * 0.5,
                  child: const SkeletonAdaptiveTileList(
                    minCount: 2,
                    maxCount: 6,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
