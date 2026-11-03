import 'package:flutter/widgets.dart';

/// Caps accessibility text scaling (ported from Orbital Bank ORB-15).
class AppTextScaleShell extends StatelessWidget {
  const AppTextScaleShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQueryData = MediaQuery.of(context);
    return MediaQuery(
      data: mediaQueryData.copyWith(
        textScaler: mediaQueryData.textScaler.clamp(maxScaleFactor: 1.1),
      ),
      child: child,
    );
  }
}
