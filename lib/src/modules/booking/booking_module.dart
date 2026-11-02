import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../application/auth/auth_guard_middleware.dart';
import '../../application/rest/rest_client.dart';
import '../../application/ui/ui_blocker_controller.dart';
import '../../application/ui/ui_blocker_pop_guard.dart';
import '../../application/widgets/global_async_loading_surface.dart';
import 'data/repositories/booking_repository_impl.dart';
import 'domain/entities/booking_module_lifecycle.dart';
import 'domain/entities/offline_quote_cache.dart';
import 'domain/entities/quote_request.dart';
import 'domain/entities/trip_summary.dart';
import 'domain/repositories/booking_repository.dart';
import 'domain/usecases/booking_usecase.dart';
import 'presentation/booking_flight_page.dart';
import 'presentation/booking_presentation_markers.dart';
import 'presentation/booking_review_page.dart';
import 'presentation/controller/booking_wizard_controller.dart';
import 'price_lock_middleware.dart';

Page<void> bookingModulePageFactory({
  required LocalKey key,
  required Widget child,
}) {
  return MaterialPage<void>(
    key: key,
    child: UiBlockerPopGuard(
      child: wrapBookingPresentationMarker('booking factory: module', child),
    ),
  );
}

Widget bookingModuleAsyncNavigationBuilder(
  BuildContext context,
  OrbitalAsyncNavigationState state,
) {
  return wrapBookingPresentationMarker(
    'booking async builder: module',
    GlobalAsyncLoadingSurface(state: state),
  );
}

Page<void> bookingReviewAsyncPageFactory({
  required LocalKey key,
  required Widget child,
  required OrbitalAsyncNavigationState state,
}) {
  return MaterialPage<void>(
    key: key,
    child: UiBlockerPopGuard(
      child: wrapBookingPresentationMarker(
        'booking async pageFactory: page',
        child,
      ),
    ),
  );
}

Widget bookingReviewAsyncNavigationBuilder(
  BuildContext context,
  OrbitalAsyncNavigationState state,
) {
  return wrapBookingPresentationMarker(
    'booking async builder: page',
    GlobalAsyncLoadingSurface(state: state),
  );
}

Page<void> bookingReviewPageFactory({
  required LocalKey key,
  required Widget child,
}) {
  return MaterialPage<void>(
    key: key,
    child: UiBlockerPopGuard(
      child: wrapBookingPresentationMarker('booking factory: page', child),
    ),
  );
}

Future<QuoteRequest> _createQuoteRequest(OrbitalResolver resolver) async {
  final wizard = resolver.get<BookingWizardController>();
  final summary = wizard.summary;
  if (summary == null) {
    throw StateError('Trip summary missing for quote');
  }
  await Future<void>.delayed(Duration.zero);
  return QuoteRequest(
    tripId: summary.tripId,
    priceEurCents: summary.priceEurCents,
  );
}

final bookingModule = OrbitalModule(
  path: '/booking',
  middlewares: const [AuthGuardMiddleware()],
  onInit: (scope) => scope.get<BookingModuleLifecycle>().onEnter(),
  onExit: (scope) => scope.get<BookingModuleLifecycle>().onLeave(),
  pageFactory: bookingModulePageFactory,
  asyncNavigationBuilder: bookingModuleAsyncNavigationBuilder,
  bindings: [
    OrbitalBinding.singleton<BookingModuleLifecycle>(
      (_) => BookingModuleLifecycle(),
    ),
    OrbitalBinding.singleton<OfflineQuoteCache>(
      (_) => OfflineQuoteCache(),
      dispose: (cache) => cache.close(),
    ),
    OrbitalBinding.lazySingleton<BookingRepository>(
      (i) => BookingRepositoryImpl(restClient: i.get<RestClient>()),
    ),
    OrbitalBinding.lazySingleton<BookingUseCase>(
      (i) => BookingUseCase(repository: i.get<BookingRepository>()),
    ),
    OrbitalBinding.singleton<BookingWizardController>(
      (i) => BookingWizardController(
        useCase: i.get<BookingUseCase>(),
        quoteCache: i.get<OfflineQuoteCache>(),
      ),
    ),
    OrbitalBinding.factoryAsync<QuoteRequest>(
      _createQuoteRequest,
      key: const OrbitalKey('review'),
    ),
  ],
  routes: [
    OrbitalPageRoute(path: '/flight', builder: bookingFlightBuild),
    OrbitalPageRoute(
      path: '/review',
      middlewares: const [PriceLockMiddleware()],
      pageFactory: bookingReviewPageFactory,
      asyncNavigationBuilder: bookingReviewAsyncNavigationBuilder,
      asyncNavigationPageFactory: bookingReviewAsyncPageFactory,
      builder: bookingReviewBuild,
    ),
  ],
);

/// Test hook invoked right before Cancel navigates to `/app/trips` (R12).
@visibleForTesting
void Function(OfflineQuoteCache cache)? debugBeforeCancelTripsNavigation;

/// Cancels the wizard via delegate URI navigation (R12).
Future<void> cancelBookingWizard(BuildContext context) async {
  final delegate = context.orbitalRouterDelegate;
  final cache = context.getOrbital<OfflineQuoteCache>();
  await cache.close();
  if (!context.mounted) {
    return;
  }
  debugBeforeCancelTripsNavigation?.call(cache);
  await delegate.pushUriAndRemoveAll(Uri.parse('/app/trips'));
}

/// Finishes the wizard and opens the issued booking receipt (R12).
Future<void> finishBookingWizard({
  required BuildContext context,
  required BookingWizardController controller,
}) async {
  final delegate = context.orbitalRouterDelegate;
  uiBlocker.show();
  try {
    try {
      final bookingId = await controller.finishBooking();
      if (!context.mounted) {
        return;
      }
      await delegate.pushUriAndRemoveAll(Uri.parse('/bookings/$bookingId'));
    } catch (_) {
      // [BookingWizardController.finishBooking] already emitted
      // [BookingWizardError] for booking failures.
    }
  } finally {
    uiBlocker.hide();
  }
}

/// Builds a [TripSummary] from trip detail fields for R09 navigation.
TripSummary tripSummaryFromDetail({
  required String tripId,
  required String title,
  required String routeLabel,
  required String flightNumber,
  required int priceEurCents,
}) {
  return TripSummary(
    tripId: tripId,
    title: title,
    routeLabel: routeLabel,
    flightNumber: flightNumber,
    priceEurCents: priceEurCents,
  );
}
