import 'package:flutter/material.dart';

import 'ui_blocker_controller.dart';

/// Blocks system back while [UiBlockerController.blocked] is true.
///
/// Mounted on routed pages (inside the navigator), unlike [UiBlockerOverlay]
/// which sits in [MaterialApp.builder] as a sibling of the navigator.
class UiBlockerPopGuard extends StatelessWidget {
  const UiBlockerPopGuard({required this.child, this.controller, super.key});

  final Widget child;

  /// Defaults to the app-wide [uiBlocker] singleton.
  final UiBlockerController? controller;

  UiBlockerController get _controller => controller ?? uiBlocker;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (!_controller.blocked) {
          return child;
        }
        return PopScope(canPop: false, child: child);
      },
    );
  }
}
