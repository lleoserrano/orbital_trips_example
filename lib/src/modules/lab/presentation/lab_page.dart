import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/theme/app_spacing.dart';

Widget labBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _LabPage();
}

class _LabPage extends StatelessWidget {
  const _LabPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Lab'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(
          'Experiments arrive in later phases. This screen is a placeholder '
          'for debug-only Orbital tooling.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
