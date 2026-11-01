import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../theme/app_spacing.dart';

/// Global router loading surface ([OrbitalRoutingConfig.asyncNavigationBuilder]).
///
/// Shown for any async route that does not define its own builder. A page or
/// module can still provide its own builder, which takes precedence (page >
/// module > global). Design: the Orbital Trips brand in focus plus a
/// progress indicator; [compact] swaps it for a slim progress bar.
class GlobalAsyncLoadingSurface extends StatelessWidget {
  const GlobalAsyncLoadingSurface({
    required this.state,
    this.compact = false,
    super.key,
  });

  final OrbitalAsyncNavigationState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final destination = state.uri.path == '/' ? 'home' : state.uri.path;

    if (compact) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Loading $destination…',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 72,
              height: 72,
              child: CircularProgressIndicator(strokeWidth: 6),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Orbital Trips', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Loading $destination…',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
