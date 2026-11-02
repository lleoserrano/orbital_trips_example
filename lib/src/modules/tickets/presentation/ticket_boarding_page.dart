import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/data/fixtures/fictitious_fixtures.dart';
import '../../../application/theme/app_spacing.dart';
import 'controller/ticket_controller.dart';

Widget ticketBoardingBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  final ticketId = routeContext.pathParams['ticketId']!;
  return TicketBoardingPage(ticketId: ticketId);
}

class TicketBoardingPage extends StatelessWidget {
  const TicketBoardingPage({required this.ticketId, super.key});

  final String ticketId;

  Future<void> _openLinkedBooking(BuildContext context) {
    final bookingId = _linkedBookingId(ticketId);
    return context.orbitalRouterDelegate.pushUri(
      Uri.parse('/bookings/$bookingId'),
    );
  }

  static String _linkedBookingId(String boardingId) {
    if (boardingId == 'TK-LIS-TYO-0312') {
      return 'OB-LIS-QXN-0312';
    }
    if (boardingId.startsWith('TK-')) {
      return 'OB-${boardingId.substring(3)}';
    }
    return 'OB-QXN-QXM-1104';
  }

  static String _headlineFor(String boardingId) {
    final bookingId = _linkedBookingId(boardingId);
    final ticket = FictitiousFixtures.ticketById(bookingId);
    if (ticket != null) {
      return '${ticket.fromCode} → ${ticket.toCode}';
    }
    return 'Orbitair QXN → QXM';
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<TicketController>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('Boarding $ticketId')),
      body: controller.watch(
        (state) => switch (state) {
          TicketInitial() => const Center(child: CircularProgressIndicator()),
          TicketReady(:final qrPayload, :final refreshedAt) => ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Text(
                _headlineFor(ticketId),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('QR payload', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              SelectableText(qrPayload, style: theme.textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Refreshed ${refreshedAt.toUtc().toIso8601String()}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton(
                onPressed: () => _openLinkedBooking(context),
                child: Text('Open booking ${_linkedBookingId(ticketId)}'),
              ),
            ],
          ),
        },
      ),
    );
  }
}
