import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/widgets/bottom_navigation_reselect.dart';
import '../../../application/widgets/error_retry_view.dart';
import '../../../application/widgets/loading_view.dart';
import '../../../application/widgets/tab_placeholder_view.dart';
import 'controller/explore_controller.dart';

Widget exploreBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _ExplorePage();
}

class _ExplorePage extends StatefulWidget {
  const _ExplorePage();

  @override
  State<_ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<_ExplorePage> {
  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<ExploreController>();

    return PrimaryScrollController(
      controller: BottomNavigationReselect.exploreScrollController,
      child: Scaffold(
        appBar: AppBar(title: const Text('Explore')),
        body: controller.watch(
          (state) => switch (state) {
            ExploreLoading() || ExploreInitial() => const LoadingView(
              label: 'Loading destinations',
            ),
            ExploreSuccess(:final data) => TabPlaceholderView(
              icon: Icons.explore_outlined,
              headline: data.name,
              message:
                  'Browse sample destinations by theme, check the weather and save places to a trip.',
              scrollController:
                  BottomNavigationReselect.exploreScrollController,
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
