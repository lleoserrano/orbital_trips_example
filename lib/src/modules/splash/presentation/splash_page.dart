import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/config/app_config.dart';
import '../../../application/theme/app_spacing.dart';

Widget splashBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _SplashPage();
}

class _SplashPage extends StatefulWidget {
  const _SplashPage();

  @override
  State<_SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<_SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  AppConfig? _config;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _controller.addStatusListener(_handleStatusChange);
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Already resolved: the router only mounts this page once the async
    // AppConfig binding is ready.
    _config ??= context.getOrbital<AppConfig>();
  }

  void _handleStatusChange(AnimationStatus status) {
    if (status == AnimationStatus.completed && context.mounted) {
      // Without onboarding the shell is next; its auth guard sends a
      // signed-out traveler to sign-in with `redirectTo` set.
      context.pushReplacementNamed(
        _config!.onboardingEnabled ? '/onboarding' : '/app',
      );
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Orbital Trips', style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${_config!.channel} build · sample data',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
