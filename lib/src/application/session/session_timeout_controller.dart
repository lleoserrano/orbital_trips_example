import 'dart:async';

import 'package:flutter/widgets.dart';

import '../auth/auth_session_controller.dart';
import 'session_timeout_state.dart';

/// Signs the traveler out automatically when the app has been backgrounded
/// for too long or the UI has gone idle for too long.
///
/// Registered as a root-level singleton (see `appBindings`) so it is
/// reachable both via DI and from the top-level [sessionTimeoutController]
/// instance wired up once in `app.dart`.
///
/// [onSessionTimeout] is a reassignable hook (defaulted to a no-op) rather
/// than a hardcoded call into the router or a snackbar, so the timer and
/// lifecycle logic here can be unit tested without pumping a real
/// `MaterialApp`/`Navigator`. `app.dart` wires the real navigation and
/// snackbar side effect once at startup.
class SessionTimeoutController with WidgetsBindingObserver {
  SessionTimeoutController({required this._authSession});

  final AuthSessionController _authSession;

  SessionTimeoutState _state = const SessionTimeoutState();
  Timer? _inactivityTimer;
  DateTime? _backgroundedAt;
  bool _attached = false;

  /// Called after a timeout sign-out has already happened
  /// (`authSession.logout()` has run). Defaults to a no-op; `app.dart`
  /// overrides it to navigate to `/auth` and show a snackbar.
  void Function() onSessionTimeout = () {};

  /// Wall-clock source for the background timeout. Reassignable so tests can
  /// plug in a fake clock (`fakeAsync` doesn't control `DateTime.now`).
  DateTime Function() now = DateTime.now;

  /// The currently active thresholds.
  SessionTimeoutState get state => _state;

  /// Starts observing app lifecycle changes and the inactivity timer.
  /// Safe to call more than once; only the first call has an effect.
  void attach() {
    if (_attached) {
      return;
    }
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
    _restartInactivityTimer();
  }

  /// Swaps the active thresholds and restarts both timers from zero: no
  /// remaining time carries over from the previous state.
  void applyState(SessionTimeoutState newState) {
    _state = newState;
    _backgroundedAt = null;
    _restartInactivityTimer();
  }

  /// Returns to the default thresholds and restarts both timers.
  void resetState() => applyState(const SessionTimeoutState());

  /// Call on every UI interaction (e.g. any tap) to reset the inactivity
  /// countdown.
  void registerInteraction() => _restartInactivityTimer();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _backgroundedAt ??= now();
      case AppLifecycleState.resumed:
        final backgroundedAt = _backgroundedAt;
        _backgroundedAt = null;
        if (backgroundedAt == null) {
          return;
        }
        final elapsed = now().difference(backgroundedAt);
        if (elapsed >= _state.backgroundTimeout && _authSession.isLoggedIn) {
          _triggerTimeoutLogout();
        } else {
          _restartInactivityTimer();
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  void _restartInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(_state.inactivityTimeout, () {
      if (_authSession.isLoggedIn) {
        _triggerTimeoutLogout();
      }
    });
  }

  void _triggerTimeoutLogout() {
    _inactivityTimer?.cancel();
    _authSession.logout();
    onSessionTimeout();
  }

  /// Cancels timers and stops observing lifecycle changes. Not required in
  /// production (this is an app-wide singleton) but exposed for tests.
  void dispose() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
    if (_attached) {
      WidgetsBinding.instance.removeObserver(this);
      _attached = false;
    }
  }
}

/// Single shared instance bound into `appBindings` and referenced directly
/// by `app.dart`, which needs to reach it before any Orbital scope exists.
final sessionTimeoutController = SessionTimeoutController(
  authSession: authSessionController,
);
