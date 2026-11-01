import 'package:flutter/material.dart';

import '../shimmer.dart';
import 'skeleton_list.dart';

/// Loading skeleton for the trips list tab.
class SkeletonTripList extends StatelessWidget {
  const SkeletonTripList({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ShimmerBox(width: 140, height: 22),
        ),
        Expanded(child: SkeletonAdaptiveTileList(showTrailing: true)),
      ],
    );
  }
}
