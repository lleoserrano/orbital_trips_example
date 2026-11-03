import 'dart:async';

import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import 'error_retry_view.dart';

/// Shown when cold-start async bindings fail (for example a forced startup
/// failure on `/splash`).
class StartupErrorView extends StatelessWidget {
  const StartupErrorView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ErrorRetryView(
        message: 'Orbital Trips could not start.\n$error',
        onRetry:
            onRetry ??
            () {
              unawaited(
                context.orbitalRouterDelegate.pushReplacementNamed('/splash'),
              );
            },
      ),
    );
  }
}
