import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/widgets/bottom_navigation_reselect.dart';
import '../../../application/widgets/error_retry_view.dart';
import '../../../application/widgets/loading_view.dart';
import '../../../application/widgets/tab_placeholder_view.dart';
import 'controller/bookings_controller.dart';

Widget bookingsBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _BookingsPage();
}

class _BookingsPage extends StatefulWidget {
  const _BookingsPage();

  @override
  State<_BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<_BookingsPage> {
  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<BookingsController>();

    return PrimaryScrollController(
      controller: BottomNavigationReselect.bookingsScrollController,
      child: Scaffold(
        appBar: AppBar(title: const Text('Bookings')),
        body: controller.watch(
          (state) => switch (state) {
            BookingsLoading() || BookingsInitial() => const LoadingView(
              label: 'Loading your bookings',
            ),
            BookingsSuccess(:final data) => TabPlaceholderView(
              icon: Icons.confirmation_number_outlined,
              headline: data.name,
              message:
                  'Flights, stays and tickets you book will be listed here, ready to open offline.',
              scrollController:
                  BottomNavigationReselect.bookingsScrollController,
              actions: [
                if (controller.linkedTripTitle != null)
                  Text('Linked trip: ${controller.linkedTripTitle}'),
                if (controller.linkedTripTitle != null)
                  const SizedBox(height: 8),
                for (final ticket in data.tickets)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.airplane_ticket_outlined),
                    title: Text(ticket.routeLabel),
                    subtitle: Text('${ticket.fromCode} → ${ticket.toCode}'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        context.pushNamed('/bookings/${ticket.id}/ticket'),
                  ),
              ],
            ),
            BookingsError() => ErrorRetryView(
              message:
                  'We couldn\'t load your bookings. Check your connection '
                  'and try again.',
              onRetry: controller.load,
            ),
          },
        ),
      ),
    );
  }
}
