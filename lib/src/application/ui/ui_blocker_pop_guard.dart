import 'package:flutter/material.dart';

import 'ui_blocker_controller.dart';

/// Blocks system back while [UiBlockerController.blocked] is true.
///
/// Mounted on routed pages (inside the navigator), unlike [UiBlockerOverlay]
/// which sits in [MaterialApp.builder] as a sibling of the navigator.
class UiBlockerPopGuard extends StatelessWidget {
  const UiBlockerPopGuard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: uiBlocker,
      builder: (context, _) {
        if (!uiBlocker.blocked) {
          return child;
        }
        return PopScope(canPop: false, child: child);
      },
    );
  }
}
