/// Configures how long a traveler can be backgrounded or idle before
/// [SessionTimeoutController] signs them out automatically.
///
/// Subclass to adjust the thresholds for a specific feature, then swap it
/// in via `SessionTimeoutController.applyState`.
class SessionTimeoutState {
  const SessionTimeoutState();

  /// How long the app can sit in the background before returning to the
  /// foreground triggers a sign-out.
  Duration get backgroundTimeout => const Duration(seconds: 30);

  /// How long the UI can go without any interaction before triggering a
  /// sign-out.
  Duration get inactivityTimeout => const Duration(seconds: 120);
}
