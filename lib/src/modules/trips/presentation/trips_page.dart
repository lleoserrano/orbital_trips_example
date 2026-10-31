import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/widgets/bottom_navigation_reselect.dart';
import '../../../application/widgets/error_retry_view.dart';
import '../../../application/widgets/loading_view.dart';
import '../../../application/widgets/tab_placeholder_view.dart';
import 'controller/trips_controller.dart';

Widget tripsBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _TripsPage();
}

class _TripsPage extends StatefulWidget {
  const _TripsPage();

  @override
  State<_TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<_TripsPage> {
  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<TripsController>();

    return PrimaryScrollController(
      controller: BottomNavigationReselect.tripsScrollController,
      child: Scaffold(
        appBar: AppBar(title: const Text('Trips')),
        body: controller.watch(
          (state) => switch (state) {
            TripsLoading() ||
            TripsInitial() => const LoadingView(label: 'Loading your trips'),
            TripsSuccess(:final data) => TabPlaceholderView(
              icon: Icons.luggage_outlined,
              headline: data.name,
              message:
                  'Itineraries, day plans and budgets will live here. Start a trip and every leg stays in one place.',
              scrollController: BottomNavigationReselect.tripsScrollController,
            ),
            TripsError() => ErrorRetryView(
              message:
                  'We couldn\'t load your trips. Check your connection '
                  'and try again.',
              onRetry: controller.load,
            ),
          },
        ),
      ),
    );
  }
}
