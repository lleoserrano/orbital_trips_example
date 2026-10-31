import 'package:orbital/orbital.dart';

/// Holds the currently mounted shell so host-level flows (sign-out) can
/// dispose its branches before navigating away.
class AppShellController extends OrbitalLifecycle {
  OrbitalShellState? _currentShell;

  OrbitalShellState? get currentShell => _currentShell;

  void attach(OrbitalShellState shell) => _currentShell = shell;

  void detach() => _currentShell = null;
}

/// Single shared instance, bound into the root Orbital scope and also
/// reachable from code above any scope, like [authSessionController].
final appShellController = AppShellController();
