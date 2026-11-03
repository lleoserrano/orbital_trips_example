import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../../../application/theme/app_spacing.dart';
import 'controller/privacy_controller.dart';

Widget privacyBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _PrivacyPage();
}

class _PrivacyPage extends StatelessWidget {
  const _PrivacyPage();

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<PrivacyController>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Privacy & logging'),
      ),
      body: controller.watch((state) {
        return switch (state) {
          PrivacyLoading() ||
          PrivacyInitial() => const Center(child: CircularProgressIndicator()),
          PrivacyError(:final message) => Center(
            child: Text(message, textAlign: TextAlign.center),
          ),
          PrivacySuccess(:final settings) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                'Log level preset',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final preset in [
                    OrbitalLoggerPreset.minimal,
                    OrbitalLoggerPreset.normal,
                    OrbitalLoggerPreset.verbose,
                  ])
                    ChoiceChip(
                      label: Text(preset.name),
                      selected: settings.preset == preset,
                      onSelected: (_) => controller.applyPreset(preset),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Categories on this device',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SwitchListTile(
                title: const Text('Route lifecycle'),
                value: settings.allows(OrbitalLogCategory.routeLifecycle),
                onChanged: (value) => controller.toggleCategory(
                  OrbitalLogCategory.routeLifecycle,
                  value,
                ),
              ),
              SwitchListTile(
                title: const Text('Module lifecycle'),
                value: settings.allows(OrbitalLogCategory.moduleLifecycle),
                onChanged: (value) => controller.toggleCategory(
                  OrbitalLogCategory.moduleLifecycle,
                  value,
                ),
              ),
              SwitchListTile(
                title: const Text('Middleware lifecycle'),
                value: settings.allows(OrbitalLogCategory.middlewareLifecycle),
                onChanged: (value) => controller.toggleCategory(
                  OrbitalLogCategory.middlewareLifecycle,
                  value,
                ),
              ),
              SwitchListTile(
                title: const Text('Failures'),
                value: settings.allows(OrbitalLogCategory.failures),
                onChanged: (value) => controller.toggleCategory(
                  OrbitalLogCategory.failures,
                  value,
                ),
              ),
            ],
          ),
        };
      }),
    );
  }
}
