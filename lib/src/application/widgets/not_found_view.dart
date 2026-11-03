import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../theme/app_spacing.dart';

/// Router-level not-found page, wired through `notFoundPageBuilder` in
/// `AppRouter`: any URI that matches no route (a stale deep link, a typo)
/// lands here instead of a blank page.
class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        // Centered while the message fits; scrolls instead of overflowing
        // when it does not (a landscape phone at large text).
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  0,
                  constraints.maxHeight - 2 * AppSpacing.xl,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.wrong_location_outlined,
                          size: AppSpacing.xxl * 1.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        header: true,
                        child: Text(
                          'Lost in transit',
                          style: textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'This page doesn\'t exist. Check the link or head back.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      FilledButton(
                        // The router shows not-found over the current stack
                        // instead of pushing a page, so `Navigator.canPop` is
                        // false here. `context.pop()` dismisses it and reports
                        // false only when nothing sits underneath (a cold-start
                        // deep link), in which case the trips tab is home.
                        onPressed: () async {
                          final delegate = context.orbitalRouterDelegate;
                          if (delegate.engine.showingNotFound &&
                              delegate.engine.stack.isEmpty) {
                            await context.pushNamedAndRemoveAll('/trips');
                            return;
                          }
                          final popped = await context.pop();
                          if (!popped && context.mounted) {
                            await context.pushNamedAndRemoveAll('/trips');
                          }
                        },
                        child: const Text('Go back'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
