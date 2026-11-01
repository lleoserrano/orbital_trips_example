import 'package:flutter/material.dart';

import '../../../../application/theme/app_spacing.dart';

/// Shown by the router while the splash route resolves its [AppConfig].
class SplashLoadingView extends StatelessWidget {
  const SplashLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Orbital Trips', style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              container: true,
              liveRegion: true,
              label: 'Preparing your trips',
              child: const SizedBox(
                width: 160,
                child: LinearProgressIndicator(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
