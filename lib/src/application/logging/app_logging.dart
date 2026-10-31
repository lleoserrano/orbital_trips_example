import 'package:orbital/orbital.dart';

/// Shared logger for the app (router, devtools, modules).
///
/// Uses a custom category set and a harbor-teal brand palette on console
/// output (`format()`).
final tripsLogger = OrbitalLogger(
  config: const OrbitalLoggerConfig(
    preset: OrbitalLoggerPreset.custom,
    categories: {
      OrbitalLogCategory.moduleLifecycle,
      OrbitalLogCategory.routeLifecycle,
      OrbitalLogCategory.middlewareLifecycle,
      OrbitalLogCategory.asyncResolution,
      OrbitalLogCategory.deepLink,
      OrbitalLogCategory.notFound,
      OrbitalLogCategory.redirect,
      OrbitalLogCategory.failures,
      OrbitalLogCategory.injectorRegister,
      OrbitalLogCategory.injectorDispose,
    },
  ),
  palette: OrbitalLogStylePalette(
    cyan: '\x1b[38;5;37m',
    red: '\x1b[38;5;203m',
    green: '\x1b[38;5;72m',
    white: '\x1b[38;5;255m',
    yellow: '\x1b[38;5;178m',
    blue: '\x1b[38;5;31m',
  ),
  adapters: [const OrbitalDeveloperAdapter()],
);
