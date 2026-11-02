import 'package:flutter/material.dart';

import 'ui_blocker_controller.dart';

/// Global invisible barrier: when [UiBlockerController.blocked], absorbs all
/// touches ([AbsorbPointer]) and blocks system back ([PopScope.canPop] false).
/// Mounted in [MaterialApp.builder], above the navigator stack.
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
        return PopScope(
          canPop: !blocked,
          child: AbsorbPointer(
            absorbing: blocked,
            child:
                child ??
                (blocked ? const SizedBox.expand() : const SizedBox.shrink()),
          ),
        );
      },
    );
  }
}
