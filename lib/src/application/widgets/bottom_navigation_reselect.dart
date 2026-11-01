import 'package:flutter/material.dart';

/// Shared scroll controllers for the shell's persistent bottom navigation,
/// so tapping an already-active tab can scroll that branch back to the top.
///
/// The shell page and the branch pages are built by separate pieces of the
/// `orbital` router (the shell holds the nav bar, each branch owns its own
/// scrollable), so the controllers live here, reachable from both sides.
/// They live as long as the app: the shell stays mounted for the whole
/// session, so nothing ever disposes them.
abstract final class BottomNavigationReselect {
  /// Scroll controller for the trips branch's placeholder list.
  static final ScrollController tripsScrollController = ScrollController();

  /// Scroll controller for the explore branch's placeholder list.
  static final ScrollController exploreScrollController = ScrollController();

  /// Scroll controller for the bookings branch's placeholder list.
  static final ScrollController bookingsScrollController = ScrollController();

  /// Scroll controller for the profile branch's placeholder list.
  static final ScrollController profileScrollController = ScrollController();

  /// Scrolls [controller] to the top when it has clients and is not already
  /// there. No-op otherwise.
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
