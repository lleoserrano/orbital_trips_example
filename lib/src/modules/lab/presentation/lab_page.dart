import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/theme/app_spacing.dart';
import '../../premium/presentation/controller/membership_controller.dart';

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
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Debug-only demos for Orbital features the trip flows rarely '
            'reach.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Demo controls', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          // Flow 6: the membership lapses here; going back to a lounge re-runs
          // the guard.
          OutlinedButton(
            onPressed: () => context.orbitalRouterDelegate.pushReplacementUri(
              Uri.parse('/splash?failStartup=1'),
            ),
            child: const Text('Fail startup'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () =>
                context.getOrbital<MembershipController>().expireMembership(),
            child: const Text('Let membership expire (sample)'),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final (label, path) in const [
            ('DI errors', '/lab/di-errors'),
            ('Router state', '/lab/router-state'),
            ('Redirect loop', '/lab/redirect-loop'),
            ('Routing config', '/lab/routing-config'),
            ('Log console', '/lab/log-console'),
            ('Debug snapshot', '/lab/snapshot'),
            ('Mini-router', '/lab/mini-router'),
            ('Nested shell', '/lab/nested-shell'),
          ])
            ListTile(
              title: Text(label),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.pushNamed(path),
            ),
        ],
      ),
    );
  }
}
