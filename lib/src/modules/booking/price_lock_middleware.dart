import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'domain/entities/quote_request.dart';
import 'presentation/controller/booking_wizard_controller.dart';

/// Locks the quoted price before `/booking/review` mounts (R20).
final class PriceLockMiddleware extends OrbitalMiddleware
    implements OrbitalAsyncMiddleware {
  const PriceLockMiddleware();

  @override
  Future<OrbitalMiddlewareResult> run(OrbitalRouteContext context) async {
    if (context.uri.queryParameters['lock'] == 'blocked') {
      return OrbitalMiddlewareResult.redirect(Uri.parse('/booking/flight'));
    }

    final restClient = context.scope.get<RestClient>();
    await restClient.fakeRequest('/booking/price-lock');

    final quote = await context.scope.getAsync<QuoteRequest>(
      key: const OrbitalKey('review'),
    );
    context.scope.get<BookingWizardController>().cacheQuote(quote);
    return OrbitalMiddlewareResult.continueNavigation;
  }
}
