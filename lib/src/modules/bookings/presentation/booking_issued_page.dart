import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/data/fixtures/fictitious_fixtures.dart';
import '../../../application/theme/app_spacing.dart';
import '../../tickets/domain/services/ticket_vault.dart';
import '../domain/entities/share_draft.dart';

Widget bookingIssuedBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  final bookingId = routeContext.pathParams['bookingId']!;
  final ticket = FictitiousFixtures.ticketById(bookingId);
  final headline = ticket != null
      ? '${ticket.fromCode} → ${ticket.toCode}'
      : 'Orbitair QXN → QXM';
  return BookingIssuedPage(
    bookingId: bookingId,
    headline: headline,
    routeLabel: ticket?.routeLabel,
  );
}

class BookingIssuedPage extends StatelessWidget {
  const BookingIssuedPage({
    required this.bookingId,
    required this.headline,
    required this.routeLabel,
    super.key,
  });

  final String bookingId;
  final String headline;
  final String? routeLabel;

  Future<void> _share(BuildContext context) async {
    final draft = context.getOrbital<ShareDraft>(
      key: const OrbitalKey('booking-share'),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Share $bookingId · ${draft.message}')),
    );
  }

  Future<void> _openTicket(BuildContext context) {
    final boardingId = TicketVaultImpl.boardingTicketIdForBooking(bookingId);
    final token = TicketVaultImpl.tokenForBookingId(bookingId);
    return context.orbitalRouterDelegate.pushUri(
      Uri(path: '/tickets/$boardingId', queryParameters: {'token': token}),
    );
  }

  Future<void> _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      context.pop();
      return Future.value();
    }
    return context.pushReplacementNamed('/bookings');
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
        title: const Text('Booking issued'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Text(headline, style: theme.textTheme.headlineMedium),
          if (routeLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(routeLabel!, style: theme.textTheme.titleMedium),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Booking $bookingId',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () => _share(context),
            child: const Text('Share'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => _openTicket(context),
            child: const Text('Open ticket'),
          ),
        ],
      ),
    );
  }
}
