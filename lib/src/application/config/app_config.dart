/// Remote app configuration fetched once per cold start by the splash.
///
/// Fictitious: the values come from [AppConfigRepositoryImpl] after a fake
/// latency hop, never from a real backend.
class AppConfig {
  const AppConfig({required this.onboardingEnabled, required this.channel});

  /// Whether cold starts show onboarding before sign-in. When false the
  /// splash goes straight to the shell, whose auth guard then asks for
  /// sign-in.
  final bool onboardingEnabled;

  /// Release channel label shown on the splash, like `preview`.
  final String channel;
}
