import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_state.dart';

/// Shorter thresholds, the kind a feature would swap in via `applyState`.
class _ShortSessionTimeoutState extends SessionTimeoutState {
  const _ShortSessionTimeoutState();

  @override
  Duration get backgroundTimeout => const Duration(seconds: 10);

  @override
  Duration get inactivityTimeout => const Duration(seconds: 45);
}

// The thresholds below are the spec (2 min idle, 30 s in the background);
// the tests read them from the state classes so retuning one place keeps
// the countdown arithmetic honest.
const _defaults = SessionTimeoutState();
const _short = _ShortSessionTimeoutState();
const _second = Duration(seconds: 1);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthSessionController authSession;
  late SessionTimeoutController controller;
  late int timeoutCount;

  setUp(() {
    authSession = AuthSessionController()..login();
    controller = SessionTimeoutController(authSession: authSession);
    timeoutCount = 0;
    controller.onSessionTimeout = () => timeoutCount++;
  });

  tearDown(() => controller.dispose());

  test('the default thresholds are 2 minutes idle and 30 seconds in the '
      'background', () {
    expect(controller.state.inactivityTimeout, const Duration(minutes: 2));
    expect(controller.state.backgroundTimeout, const Duration(seconds: 30));
  });

  test('expires after the configured idle time and signs out', () {
    fakeAsync((async) {
      controller.attach();

      async.elapse(_defaults.inactivityTimeout - _second);
      expect(timeoutCount, 0);
      expect(authSession.isLoggedIn, isTrue);

      async.elapse(_second);
      expect(timeoutCount, 1);
      expect(authSession.isLoggedIn, isFalse);
    });
  });

  test('activity resets the idle countdown', () {
    fakeAsync((async) {
      controller.attach();

      async.elapse(_defaults.inactivityTimeout - _second * 5);
      controller.registerInteraction();

      // The original deadline (counted from attach) passes with no timeout.
      async.elapse(_second * 6);
      expect(timeoutCount, 0);

      // The new deadline (counted from the interaction) does fire.
      async.elapse(_defaults.inactivityTimeout - _second * 6);
      expect(timeoutCount, 1);
    });
  });

  test('attach is idempotent: a second call does not restart the timer', () {
    fakeAsync((async) {
      controller.attach();
      async.elapse(_defaults.inactivityTimeout - _second);
      controller.attach();

      async.elapse(_second);
      expect(timeoutCount, 1);
    });
  });

  test('resuming after the background threshold signs out', () {
    fakeAsync((async) {
      controller
        ..now = async.getClock(DateTime(2026)).now
        ..attach();

      controller.didChangeAppLifecycleState(AppLifecycleState.paused);
      async.elapse(_defaults.backgroundTimeout);
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);

      expect(timeoutCount, 1);
      expect(authSession.isLoggedIn, isFalse);
    });
  });

  test('resuming before the background threshold keeps the session and '
      'restarts the idle countdown', () {
    fakeAsync((async) {
      controller
        ..now = async.getClock(DateTime(2026)).now
        ..attach();

      // Hidden then inactive: the first transition starts the clock.
      controller.didChangeAppLifecycleState(AppLifecycleState.hidden);
      async.elapse(_second * 10);
      controller.didChangeAppLifecycleState(AppLifecycleState.inactive);
      async.elapse(_defaults.backgroundTimeout - _second * 11);
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(timeoutCount, 0);
      expect(authSession.isLoggedIn, isTrue);

      // A resume that follows no background period changes nothing.
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      controller.didChangeAppLifecycleState(AppLifecycleState.detached);

      // The idle countdown restarted at the first resume.
      async.elapse(_defaults.inactivityTimeout - _second);
      expect(timeoutCount, 0);
      async.elapse(_second);
      expect(timeoutCount, 1);
    });
  });

  test('applyState mid-countdown switches the threshold and restarts the '
      'timer', () {
    fakeAsync((async) {
      controller.attach();

      async.elapse(_second * 15);
      controller.applyState(const _ShortSessionTimeoutState());
      expect(controller.state, isA<_ShortSessionTimeoutState>());

      async.elapse(_short.inactivityTimeout - _second);
      expect(timeoutCount, 0);
      async.elapse(_second);
      expect(timeoutCount, 1);
    });
  });

  test('resetState restores the default threshold and restarts the timer', () {
    fakeAsync((async) {
      controller.attach();
      controller.applyState(const _ShortSessionTimeoutState());

      async.elapse(_short.inactivityTimeout - _second * 15);
      controller.resetState();

      async.elapse(_defaults.inactivityTimeout - _second);
      expect(timeoutCount, 0);
      async.elapse(_second);
      expect(timeoutCount, 1);
    });
  });

  test('signed out, neither idling nor a long background period fires', () {
    fakeAsync((async) {
      authSession.logout();
      controller
        ..now = async.getClock(DateTime(2026)).now
        ..attach();

      async.elapse(_defaults.inactivityTimeout);
      controller.didChangeAppLifecycleState(AppLifecycleState.paused);
      async.elapse(_defaults.backgroundTimeout);
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);

      expect(timeoutCount, 0);
    });
  });

  test('with no onSessionTimeout hook installed, a timeout still signs '
      'out', () {
    fakeAsync((async) {
      final session = AuthSessionController()..login();
      final unhooked = SessionTimeoutController(authSession: session)..attach();
      addTearDown(unhooked.dispose);

      async.elapse(_defaults.inactivityTimeout);
      expect(session.isLoggedIn, isFalse);
    });
  });

  test('dispose cancels the countdown', () {
    fakeAsync((async) {
      controller.attach();
      controller.dispose();

      async.elapse(_defaults.inactivityTimeout * 2);
      expect(timeoutCount, 0);
      expect(authSession.isLoggedIn, isTrue);
    });
  });
}
