import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/widgets/bottom_navigation_reselect.dart';
import '../../../application/widgets/error_retry_view.dart';
import '../../../application/widgets/skeletons/skeleton_explore.dart';
import '../domain/services/weather_service.dart';
import 'controller/explore_controller.dart';

Widget exploreOfflineMapBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return const Scaffold(body: Center(child: Text('Offline map')));
}

Widget exploreAboutBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return Scaffold(
    appBar: AppBar(title: const Text('About Explore')),
    body: const Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        'Explore uses fictitious destinations only. This page has no DI scope (R03).',
      ),
    ),
  );
}

Widget exploreDestinationBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  final id = routeContext.pathParams['destinationId']!;
  final showMap = routeContext.fragment == 'map';
  return Scaffold(
    appBar: AppBar(title: Text('Destination $id')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Destination id: $id'),
        if (showMap) const Text('Map anchor (#map) is active.'),
      ],
    ),
  );
}

Widget exploreBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return _ExplorePage(routeContext: routeContext);
}

class _ExplorePage extends StatefulWidget {
  const _ExplorePage({required this.routeContext});

  final OrbitalRouteContext routeContext;

  @override
  State<_ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<_ExplorePage> {
  var _tagsApplied = false;
  late final Future<String> _weatherSummary;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tagsApplied) {
      return;
    }
    _tagsApplied = true;
    // C12: isReady<WeatherService>() only reports readiness, it never starts
    // the async binding. Resolve it once here, then rebuild so the warm-up
    // line gives way to the summary.
    _weatherSummary = context.orbitalScope.getAsync<WeatherService>().then((
      service,
    ) {
      if (mounted) setState(() {});
      return service.summaryFor('dest-qxn');
    });
    // Nothing listens until the service is ready; disposing module:/explore
    // while it is pending must not surface as an uncaught error.
    _weatherSummary.ignore();
    final tags = widget.routeContext.queryParametersAll['tag'] ?? const [];
    if (tags.isNotEmpty) {
      context.getOrbital<ExploreController>().applyTags(tags);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<ExploreController>();
    final scope = context.orbitalScope;
    final weatherReady = scope.isReady<WeatherService>();

    return PrimaryScrollController(
      controller: BottomNavigationReselect.exploreScrollController,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Explore'),
          actions: [
            TextButton(
              onPressed: () => context.pushNamed('/explore/about'),
              child: const Text('About'),
            ),
          ],
        ),
        body: controller.watch(
          (state) => switch (state) {
            ExploreLoading() || ExploreInitial() => const SkeletonExplore(),
            ExploreSuccess(:final data, :final activeTags) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(data.name, style: Theme.of(context).textTheme.titleMedium),
                if (activeTags.isNotEmpty)
                  Text('Filters: ${activeTags.join(', ')}'),
                if (weatherReady)
                  FutureBuilder<String>(
                    future: _weatherSummary,
                    builder: (context, snapshot) {
                      return Text(snapshot.data ?? 'Weather loading…');
                    },
                  )
                else
                  const Text('Weather warms up…'),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.pushNamed('/explore/offline-map'),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Offline map'),
                ),
                const SizedBox(height: 12),
                for (final destination in data.destinations)
                  ListTile(
                    title: Text(destination.displayName),
                    subtitle: Text(destination.region),
                    onTap: () =>
                        context.pushNamed('/explore/${destination.id}#map'),
                  ),
              ],
            ),
            ExploreError() => ErrorRetryView(
              message:
                  'We couldn\'t load destinations. Check your connection '
                  'and try again.',
              onRetry: controller.load,
            ),
          },
        ),
      ),
    );
  }
}
