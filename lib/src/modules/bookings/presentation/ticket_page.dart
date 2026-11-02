import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/data/fixtures/fictitious_fixtures.dart';
import '../../../application/theme/app_spacing.dart';
import '../domain/entities/ticket.dart';

Widget ticketBuild(BuildContext context, OrbitalRouteContext routeContext) {
  // BookingsTicketMiddleware blocks unknown ids before this page is built.
  final ticketId =
      routeContext.pathParams['ticketId'] ??
      routeContext.pathParams['bookingId']!;
  final ticket =
      FictitiousFixtures.ticketById(ticketId) ??
      Ticket(
        id: ticketId,
        routeLabel: 'Orbitair QXN → QXM',
        fromCode: 'QXN',
        toCode: 'QXM',
      );
  return _TicketPage(ticket: ticket);
}

class _TicketPage extends StatelessWidget {
  const _TicketPage({required this.ticket});

  final Ticket ticket;

  /// Pops to the list when the ticket was opened from it; a deep-linked
  /// ticket is alone in the Bookings stack, so it is replaced by the list.
  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      context.pop();
    } else {
      context.pushReplacementNamed('/bookings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => _back(context),
        ),
        title: Text(ticket.routeLabel),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Text(
            '${ticket.fromCode} → ${ticket.toCode}',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Ticket ${ticket.id}',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
