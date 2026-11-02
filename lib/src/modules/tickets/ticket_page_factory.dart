import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../application/ui/ui_blocker_pop_guard.dart';
import '../../application/widgets/global_async_loading_surface.dart';

/// Slide-up transition for the async boarding-pass route (R24).
Page<void> ticketSlideUpPageFactory({
  required LocalKey key,
  required Widget child,
}) {
  return _TicketSlideUpPage(key: key, child: child);
}

Page<void> ticketSlideUpAsyncPageFactory({
  required LocalKey key,
  required Widget child,
  required OrbitalAsyncNavigationState state,
}) {
  return _TicketSlideUpPage(key: key, child: child);
}

Widget ticketSlideUpAsyncNavigationBuilder(
  BuildContext context,
  OrbitalAsyncNavigationState state,
) {
  return GlobalAsyncLoadingSurface(state: state);
}

class _TicketSlideUpPage extends Page<void> {
  const _TicketSlideUpPage({required LocalKey key, required this.child})
    : super(key: key);

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) {
    return PageRouteBuilder<void>(
      settings: this,
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) =>
          UiBlockerPopGuard(child: child),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }
}
