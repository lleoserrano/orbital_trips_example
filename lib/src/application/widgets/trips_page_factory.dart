import 'package:flutter/material.dart';

import '../ui/ui_blocker_pop_guard.dart';

/// Global `OrbitalPageFactory`: every host-level route (onboarding, auth,
/// lab, not-found) fades in with a subtle 3% upward slide.
Page<void> tripsPageFactory({required LocalKey key, required Widget child}) {
  return _TripsPage(
    key: key,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 220),
    transition: (animation, child) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    ),
    child: UiBlockerPopGuard(child: child),
  );
}

/// Tab `OrbitalPageFactory`: set once on the `OrbitalShellRoute` and
/// inherited by every branch (trips, explore, bookings, profile). Pushes
/// inside a tab slide in horizontally; host routes keep [tripsPageFactory].
Page<void> tripsTabPageFactory({required LocalKey key, required Widget child}) {
  return _TripsPage(
    key: key,
    duration: const Duration(milliseconds: 260),
    reverseDuration: const Duration(milliseconds: 200),
    transition: (animation, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(animation),
      child: child,
    ),
    child: UiBlockerPopGuard(child: child),
  );
}

class _TripsPage extends Page<void> {
  const _TripsPage({
    required LocalKey key,
    required this.duration,
    required this.reverseDuration,
    required this.transition,
    required this.child,
  }) : super(key: key);

  final Duration duration;
  final Duration reverseDuration;
  final Widget Function(Animation<double> animation, Widget child) transition;
  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) {
    return PageRouteBuilder<void>(
      settings: this,
      transitionDuration: duration,
      reverseTransitionDuration: reverseDuration,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          transition(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
            child,
          ),
    );
  }
}
