import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Placeholder body for a tab that only exists as a scaffold in phase F0.
///
/// Left-aligned: a tonal icon, the tab's headline and one sentence on what
/// the tab will hold, plus optional [actions] below.
class TabPlaceholderView extends StatelessWidget {
  const TabPlaceholderView({
    required this.icon,
    required this.headline,
    required this.message,
    this.actions = const [],
    this.scrollController,
    super.key,
  });

  final IconData icon;
  final String headline;
  final String message;
  final List<Widget> actions;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Icon(
                  icon,
                  size: 32,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(headline, style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          ...actions,
        ],
        const SizedBox(height: 600),
      ],
    );
  }
}
