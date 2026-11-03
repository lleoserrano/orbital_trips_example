import 'package:orbital/orbital.dart';

/// In-memory privacy/logging preferences driving [OrbitalLogger.reconfigure].
class PrivacyLogSettings {
  const PrivacyLogSettings({required this.preset, required this.categories});

  final OrbitalLoggerPreset preset;
  final Set<OrbitalLogCategory> categories;

  bool allows(OrbitalLogCategory category) => categories.contains(category);

  PrivacyLogSettings copyWith({
    OrbitalLoggerPreset? preset,
    Set<OrbitalLogCategory>? categories,
    bool? routeLifecycle,
    bool? moduleLifecycle,
    bool? middlewareLifecycle,
    bool? failures,
  }) {
    final nextCategories = Set<OrbitalLogCategory>.of(
      categories ?? this.categories,
    );
    void toggle(OrbitalLogCategory cat, bool? value) {
      if (value == null) return;
      value ? nextCategories.add(cat) : nextCategories.remove(cat);
    }

    toggle(OrbitalLogCategory.routeLifecycle, routeLifecycle);
    toggle(OrbitalLogCategory.moduleLifecycle, moduleLifecycle);
    toggle(OrbitalLogCategory.middlewareLifecycle, middlewareLifecycle);
    toggle(OrbitalLogCategory.failures, failures);

    return PrivacyLogSettings(
      preset: preset ?? this.preset,
      categories: nextCategories,
    );
  }

  OrbitalLoggerConfig toLoggerConfig({bool colored = true}) {
    return OrbitalLoggerConfig(
      preset: preset,
      colored: colored,
      categories: categories,
    );
  }

  static PrivacyLogSettings fromLoggerConfig(OrbitalLoggerConfig config) {
    return PrivacyLogSettings(
      preset: config.preset,
      categories: Set<OrbitalLogCategory>.of(config.categories),
    );
  }
}
