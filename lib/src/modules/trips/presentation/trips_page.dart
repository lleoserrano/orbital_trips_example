import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/shell/shell_peer_controllers.dart';
import '../../../application/widgets/bottom_navigation_reselect.dart';
import '../../../application/widgets/error_retry_view.dart';
import '../../../application/widgets/skeletons/skeleton_trip_list.dart';
import '../../../application/widgets/trip_list_tile.dart';
import 'controller/trips_list_controller.dart';

Widget tripsBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _TripsListPage();
}

class _TripsListPage extends StatefulWidget {
  const _TripsListPage();

  @override
  State<_TripsListPage> createState() => _TripsListPageState();
}

class _TripsListPageState extends State<_TripsListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final controller = context.getOrbital<TripsListController>();
      final scope = context.orbitalScope;
      if (scope.isRegistered<ShellPeerControllers>()) {
        scope.get<ShellPeerControllers>().registerTrips(controller);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<TripsListController>();

    return PrimaryScrollController(
      controller: BottomNavigationReselect.tripsScrollController,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Trips'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: controller.refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.pushNamed('/trips/new'),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New trip'),
        ),
        body: controller.watch(
          (state) => switch (state) {
            TripsListLoading() ||
            TripsListInitial() => const SkeletonTripList(),
            TripsListSuccess(:final trips) => ListView(
              controller: BottomNavigationReselect.tripsScrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Text(
                  'Your trips',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final trip in trips)
                  TripListTile(
                    title: trip.title,
                    subtitle: trip.dateLabel,
                    onTap: () {
                      controller.selectTrip(trip.id);
                      context.pushNamed('/trips/${trip.id}');
                    },
                  ),
              ],
            ),
            TripsListError() => ErrorRetryView(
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
