import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/theme/app_spacing.dart';

Widget onboardingBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _OnboardingPage();
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(),
                        const _RouteLine(from: 'LIS', to: 'TYO'),
                        const SizedBox(height: AppSpacing.xxl),
                        Semantics(
                          header: true,
                          child: Text(
                            'Every leg of the trip, in one place.',
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Plan trips, explore places and keep your bookings '
                          'together. Everything here is sample data.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(flex: 2),
                        FilledButton(
                          onPressed: () => context.pushNamed('/auth'),
                          child: const Text('Get started'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Origin and destination codes joined by a flight path: the one visual
/// signature of the app, a boarding-pass route line.
class _RouteLine extends StatelessWidget {
  const _RouteLine({required this.from, required this.to});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final codeStyle = theme.textTheme.headlineMedium?.copyWith(
      color: colorScheme.primary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget dot() => Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colorScheme.primary, width: 2),
      ),
    );
    Widget line() =>
        Expanded(child: Divider(color: colorScheme.outline, thickness: 1.5));

    // A decorative graphic (screen readers get the label instead), so its
    // codes stop growing at 1.3x text: past that the row cannot fit a phone.
    return Semantics(
      label: 'Sample route from $from to $to',
      child: ExcludeSemantics(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Row(
            children: [
              Text(from, style: codeStyle),
              const SizedBox(width: AppSpacing.sm),
              dot(),
              line(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Icon(Icons.flight_rounded, color: colorScheme.tertiary),
              ),
              line(),
              dot(),
              const SizedBox(width: AppSpacing.sm),
              Text(to, style: codeStyle),
            ],
          ),
        ),
      ),
    );
  }
}
