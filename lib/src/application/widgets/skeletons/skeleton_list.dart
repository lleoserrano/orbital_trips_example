import 'package:flutter/material.dart';

import '../shimmer.dart';

/// List row skeleton: circular avatar + two text lines.
class SkeletonTile extends StatelessWidget {
  const SkeletonTile({
    this.avatarSize = 40,
    this.showTrailing = false,
    super.key,
  });

  final double avatarSize;
  final bool showTrailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          ShimmerBox(
            width: avatarSize,
            height: avatarSize,
            borderRadius: BorderRadius.circular(avatarSize / 2),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: double.infinity, height: 14),
                SizedBox(height: 8),
                ShimmerBox(width: 140, height: 12),
              ],
            ),
          ),
          if (showTrailing) ...[
            const SizedBox(width: 16),
            const ShimmerBox(width: 48, height: 12),
          ],
        ],
      ),
    );
  }
}

/// Rectangular card shimmer block.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    this.height = 120,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    super.key,
  });

  final double height;
  final double? width;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ShimmerBox(width: width, height: height, borderRadius: borderRadius);
  }
}

/// Fits [count] tiles inside [availableHeight] (landscape-safe).
class SkeletonAdaptiveTileList extends StatelessWidget {
  const SkeletonAdaptiveTileList({
    this.minCount = 3,
    this.maxCount = 8,
    this.showTrailing = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    super.key,
  });

  final int minCount;
  final int maxCount;
  final bool showTrailing;
  final EdgeInsetsGeometry padding;

  static const _tileHeight = 60.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxFit = (constraints.maxHeight / _tileHeight).floor();
        final count = maxFit.clamp(minCount, maxCount);
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          child: Column(
            children: [
              for (var i = 0; i < count; i++)
                SkeletonTile(showTrailing: showTrailing),
            ],
          ),
        );
      },
    );
  }
}
