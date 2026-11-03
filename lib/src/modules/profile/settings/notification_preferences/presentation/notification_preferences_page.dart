import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../../../application/theme/app_spacing.dart';
import 'controller/notification_preferences_controller.dart';

Widget notificationPreferencesBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return const _NotificationPreferencesPage();
}

class _NotificationPreferencesPage extends StatelessWidget {
  const _NotificationPreferencesPage();

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<NotificationPreferencesController>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Notifications'),
      ),
      body: controller.watch((state) {
        return switch (state) {
          NotificationPreferencesLoading() ||
          NotificationPreferencesInitial() => const Center(
            child: CircularProgressIndicator(),
          ),
          NotificationPreferencesError(:final message) => Center(
            child: Text(message, textAlign: TextAlign.center),
          ),
          NotificationPreferencesSuccess(:final preferences) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              SwitchListTile(
                title: const Text('Trip reminders'),
                subtitle: const Text('Sample alerts before a leg departs'),
                value: preferences.tripReminders,
                onChanged: controller.toggleTripReminders,
              ),
              SwitchListTile(
                title: const Text('Explore highlights'),
                subtitle: const Text('Weekly picks from the sample catalog'),
                value: preferences.exploreHighlights,
                onChanged: controller.toggleExploreHighlights,
              ),
            ],
          ),
        };
      }),
    );
  }
}
