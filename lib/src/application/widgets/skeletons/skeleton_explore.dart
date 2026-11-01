import 'package:flutter/material.dart';

import '../shimmer.dart';
import 'skeleton_list.dart';

/// Explore tab loading skeleton.
class SkeletonExplore extends StatelessWidget {
  const SkeletonExplore({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ShimmerBox(width: 180, height: 20),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: ShimmerBox(width: double.infinity, height: 36),
        ),
        const SizedBox(height: 16),
        const Expanded(child: SkeletonAdaptiveTileList()),
      ],
    );
  }
}
