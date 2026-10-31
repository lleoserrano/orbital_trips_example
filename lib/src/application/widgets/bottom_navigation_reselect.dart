import 'package:flutter/material.dart';

/// Shared scroll controllers for the shell's persistent bottom navigation,
/// so tapping an already-active tab can scroll that branch back to the top.
abstract final class BottomNavigationReselect {
  static final ScrollController tripsScrollController = ScrollController();

  static final ScrollController exploreScrollController = ScrollController();

  static final ScrollController bookingsScrollController = ScrollController();

  static final ScrollController profileScrollController = ScrollController();

  static void scrollToTop(ScrollController controller) {
    if (controller.hasClients && controller.offset > 0) {
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }
}
