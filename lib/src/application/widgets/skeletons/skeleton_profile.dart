import 'package:flutter/material.dart';

import '../shimmer.dart';
import 'skeleton_list.dart';

/// Profile tab loading skeleton (landscape-safe: scroll + adaptive count).
class SkeletonProfile extends StatelessWidget {
  const SkeletonProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const ShimmerBox(
                  width: 88,
                  height: 88,
                  borderRadius: BorderRadius.all(Radius.circular(44)),
                ),
                const SizedBox(height: 16),
                const ShimmerBox(width: 160, height: 20),
                const SizedBox(height: 24),
                SizedBox(
                  height: constraints.maxHeight * 0.45,
                  child: const SkeletonAdaptiveTileList(
                    minCount: 2,
                    maxCount: 5,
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
