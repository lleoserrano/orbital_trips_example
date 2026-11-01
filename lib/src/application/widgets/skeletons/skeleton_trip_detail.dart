import 'package:flutter/material.dart';

import '../shimmer.dart';
import 'skeleton_list.dart';

/// Loading skeleton for trip detail (budget cards + lines).
class SkeletonTripDetail extends StatelessWidget {
  const SkeletonTripDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                SkeletonCard(height: 160),
                SizedBox(height: 16),
                SkeletonCard(height: 100),
                SizedBox(height: 24),
                ShimmerBox(width: double.infinity, height: 14),
                SizedBox(height: 10),
                ShimmerBox(width: double.infinity, height: 14),
                SizedBox(height: 10),
                ShimmerBox(width: 200, height: 14),
              ],
            ),
          ),
        );
      },
    );
  }
}
