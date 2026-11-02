import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/repositories/booking_repository.dart';

Future<OrbitalContainer> createBookingTestScope({
  RestClient? restClient,
  BookingRepository? bookingRepository,
}) async {
  final root = OrbitalContainer.createRoot(
    logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
  );
  addTearDown(root.dispose);
  root.register(
    OrbitalBinding.singleton<RestClient>((_) => restClient ?? RestClient()),
  );
  for (final binding in bookingModule.bindings) {
    if (bookingRepository != null && binding.valueType == BookingRepository) {
      root.register(
        OrbitalBinding.lazySingleton<BookingRepository>(
          (_) => bookingRepository,
        ),
      );
      continue;
    }
    root.register(binding);
  }
  await root.initialize();
  return root;
}
