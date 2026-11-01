import 'package:flutter/material.dart';

/// Animated shimmer placeholder box (bank-style, no extra packages).
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.baseColor,
    this.highlightColor,
    super.key,
  });

  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final base = widget.baseColor ?? colorScheme.surfaceContainerHighest;
    final highlight = widget.highlightColor ?? colorScheme.surfaceContainerHigh;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(color: base, borderRadius: widget.borderRadius),
      clipBehavior: Clip.antiAlias,
      child: disableAnimations
          ? const SizedBox.expand()
          : AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [base, highlight, base],
                      stops: const [0.35, 0.5, 0.65],
                      transform: _SlideGradientTransform(_controller.value),
                    ).createShader(bounds);
                  },
                  child: const SizedBox.expand(),
                );
              },
            ),
    );
  }
}

class _SlideGradientTransform extends GradientTransform {
  const _SlideGradientTransform(this.t);

  final double t;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final dx = (t * 2 - 1) * bounds.width;
    return Matrix4.translationValues(dx, 0, 0);
  }
}
