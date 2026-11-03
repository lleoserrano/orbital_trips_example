import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/shell/shell_peer_controllers.dart';
import '../../../modules/booking/booking_module.dart';
import '../../../application/widgets/skeletons/skeleton_trip_detail.dart';
import 'controller/trip_detail_controller.dart';
import 'controller/trips_list_controller.dart';
import 'widgets/follow_flight_button.dart';

Widget tripDetailBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return TripDetailPage(routeContext: routeContext);
}

class TripDetailPage extends StatefulWidget {
  const TripDetailPage({required this.routeContext, super.key});

  final OrbitalRouteContext routeContext;

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) {
      return;
    }
    _loadStarted = true;
    final tripId = widget.routeContext.pathParams['tripId']!;
    final scope = context.orbitalScope;
    if (scope.isRegistered<ShellPeerControllers>()) {
      scope.get<ShellPeerControllers>().registerTrips(
        context.getOrbital<TripsListController>(),
      );
    }
    context.getOrbital<TripDetailController>().load(tripId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<TripDetailController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Trip')),
      body: controller.watch(
        (state) => switch (state) {
          TripDetailLoading() ||
          TripDetailInitial() => const SkeletonTripDetail(),
          TripDetailSuccess(:final detail) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Visits: ${controller.visitCount}'),
              const SizedBox(height: 8),
              Text(
                detail.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(detail.dateLabel),
              const SizedBox(height: 16),
              Text(
                'Budget (EUR): ${controller.formatEur(detail.budgetEurCents)}',
              ),
              Text(
                'Budget (JPY): ${controller.formatJpy(detail.budgetJpyCents)}',
              ),
              const SizedBox(height: 24),
              FollowFlightButton(flightNumber: detail.flightNumber),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  final summary = tripSummaryFromDetail(
                    tripId: detail.id,
                    title: detail.title,
                    routeLabel: 'Orbitair QXN → QXM',
                    flightNumber: detail.flightNumber,
                    priceEurCents: detail.budgetEurCents,
                  );
                  // `/booking` lives on the root router. Escalating from the shell
                  // branch drops route arguments, so push on the root delegate.
                  context.orbitalRouterDelegate.pushNamed(
                    '/booking/flight',
                    arguments: summary,
                  );
                },
                child: const Text('Book this trip'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  context.getOrbital<TripsListController>().selectTrip(
                    detail.id,
                  );
                  OrbitalShellContext.of(context).switchBranch(2);
                },
                child: const Text('View bookings for this trip'),
              ),
              const SizedBox(height: 12),
              for (var day = 1; day <= detail.dayCount; day++)
                ListTile(
                  title: Text('Day $day'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.pushNamed('/trips/${detail.id}/days/$day'),
                ),
            ],
          ),
          TripDetailError(:final message) => Center(child: Text(message)),
        },
      ),
    );
  }
}
