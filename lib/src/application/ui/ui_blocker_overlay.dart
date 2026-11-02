import 'package:flutter/material.dart';

import 'ui_blocker_controller.dart';

/// Global invisible barrier: when [UiBlockerController.blocked], absorbs all
/// touches ([AbsorbPointer]). System back is blocked by [UiBlockerPopGuard]
/// on routed pages (this overlay sits beside the navigator in
/// [MaterialApp.builder]).
class UiBlockerOverlay extends StatelessWidget {
  const UiBlockerOverlay({required this.controller, this.child, super.key});

  final UiBlockerController controller;

  /// Optional content below the barrier (used in widget tests).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final blocked = controller.blocked;
        return AbsorbPointer(
          absorbing: blocked,
          child:
              child ??
              (blocked ? const SizedBox.expand() : const SizedBox.shrink()),
        );
      },
    );
  }
}
