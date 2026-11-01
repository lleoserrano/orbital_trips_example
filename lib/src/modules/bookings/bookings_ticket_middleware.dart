import 'package:orbital/orbital.dart';

import '../../application/data/fixtures/fictitious_fixtures.dart';

/// Synchronous module middleware for the Bookings branch.
///
/// Runs on every Bookings route, after the shell's [AuthGuardMiddleware]
/// (the host stack resolves the shell before the branch engine runs its own
/// pipeline). It continues for the list and for tickets the traveler holds,
/// and blocks a ticket URI that matches no booking, so a stale link never
/// renders an empty ticket page. Inside the shell a blocked branch
/// navigation surfaces as `OrbitalShellState.switchError`.
final class BookingsTicketMiddleware extends OrbitalMiddleware {
  const BookingsTicketMiddleware();

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) {
    final ticketId = context.pathParams['ticketId'];
    if (ticketId == null || FictitiousFixtures.ticketById(ticketId) != null) {
      return OrbitalMiddlewareResult.continueNavigation;
    }
    return OrbitalMiddlewareResult.block(
      message: 'No booking holds ticket $ticketId.',
    );
  }
}
