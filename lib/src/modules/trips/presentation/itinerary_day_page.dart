import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/widgets/skeletons/skeleton_itinerary_day.dart';
import 'controller/itinerary_day_controller.dart';

Widget itineraryDayBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return ItineraryDayPage(routeContext: routeContext);
}

class ItineraryDayPage extends StatefulWidget {
  const ItineraryDayPage({required this.routeContext, super.key});

  final OrbitalRouteContext routeContext;

  @override
  State<ItineraryDayPage> createState() => _ItineraryDayPageState();
}

class _ItineraryDayPageState extends State<ItineraryDayPage> {
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) {
      return;
    }
    _loadStarted = true;
    final tripId = widget.routeContext.pathParams['tripId']!;
    final dayIndex = int.parse(widget.routeContext.pathParams['dayIndex']!);
    context.getOrbital<ItineraryDayController>().load(
      tripId: tripId,
      dayIndex: dayIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<ItineraryDayController>();
    final tripId = widget.routeContext.pathParams['tripId']!;
    final dayIndex = widget.routeContext.pathParams['dayIndex']!;
    final moduleTitle = context.getOrbital<TripsUseCaseMarker>().moduleLabel;

    return Scaffold(
      appBar: AppBar(title: Text('Day $dayIndex')),
      body: controller.watch(
        (state) => switch (state) {
          ItineraryDayLoading() ||
          ItineraryDayInitial() => const SkeletonItineraryDay(),
          ItineraryDaySuccess(:final day) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(day.title, style: Theme.of(context).textTheme.titleLarge),
              Text('Trip $tripId · $moduleTitle'),
              const SizedBox(height: 16),
              for (final activity in day.activities)
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(activity),
                ),
              OutlinedButton(
                onPressed: () =>
                    OrbitalShellContext.of(context).switchBranch(1),
                child: const Text('Explore'),
              ),
            ],
          ),
          ItineraryDayError(:final message) => Center(child: Text(message)),
        },
      ),
    );
  }
}

/// Marker binding from the trips module scope (I02 hierarchical lookup).
class TripsUseCaseMarker {
  const TripsUseCaseMarker({required this.moduleLabel});

  final String moduleLabel;
}
