import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/repositories/booking_repository.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'delayed_throwing_booking_repository.dart';

void main() {
  test(
    'finish failure after scope dispose does not emit error state',
    () async {
      final root = OrbitalContainer.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      root.register(OrbitalBinding.singleton<RestClient>((_) => RestClient()));
      for (final binding in bookingModule.bindings) {
        if (binding.valueType == BookingRepository) {
          root.register(
            OrbitalBinding.lazySingleton<BookingRepository>(
              (_) => DelayedThrowingBookingRepository(),
            ),
          );
          continue;
        }
        root.register(binding);
      }
      await root.initialize();
      final controller = root.get<BookingWizardController>();
      controller.startFromSummary(
        const TripSummary(
          tripId: 'qxx-qxm-2027',
          title: 'Vexley → Spires',
          routeLabel: 'Orbitair QXN → QXM',
          flightNumber: 'Orbitair 1234',
          priceEurCents: 120_000,
        ),
      );
      controller.updatePassengerName('Sample Traveler');

      final finishFuture = controller.finishBooking();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await root.dispose();
      try {
        await finishFuture;
      } catch (_) {}
      expect(controller.state, isA<BookingWizardFinishing>());
      expect(controller.state, isNot(isA<BookingWizardError>()));
    },
  );

  test('Q07 stale finish failure does not emit BookingWizardError', () {
    fakeAsync((async) {
      final root = OrbitalContainer.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      root.register(OrbitalBinding.singleton<RestClient>((_) => RestClient()));
      for (final binding in bookingModule.bindings) {
        if (binding.valueType == BookingRepository) {
          root.register(
            OrbitalBinding.lazySingleton<BookingRepository>(
              (_) => DelayedThrowingBookingRepository(),
            ),
          );
          continue;
        }
        root.register(binding);
      }
      root.initialize();
      async.flushMicrotasks();
      final controller = root.get<BookingWizardController>()
        ..startFromSummary(
          const TripSummary(
            tripId: 'qxx-qxm-2027',
            title: 'Vexley → Spires',
            routeLabel: 'Orbitair QXN → QXM',
            flightNumber: 'Orbitair 1234',
            priceEurCents: 120_000,
          ),
        )
        ..updatePassengerName('Sample Traveler');

      final firstFinish = controller.finishBooking();
      unawaited(firstFinish.catchError((Object _) => ''));
      async.elapse(const Duration(milliseconds: 100));
      final secondFinish = controller.finishBooking();
      unawaited(secondFinish.catchError((Object _) => ''));
      async.elapse(const Duration(milliseconds: 450));
      expect(controller.state, isA<BookingWizardFinishing>());
      expect(controller.state, isNot(isA<BookingWizardError>()));

      async.elapse(const Duration(milliseconds: 50));
      async.flushMicrotasks();
      expect(controller.state, isA<BookingWizardError>());
    });
  });
}
