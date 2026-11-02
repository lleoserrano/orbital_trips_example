import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';

Future<OrbitalContainer> createBookingTestScope() async {
  final root = OrbitalContainer.createRoot(
    logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
  );
  addTearDown(root.dispose);
  root.register(OrbitalBinding.singleton<RestClient>((_) => RestClient()));
  for (final binding in bookingModule.bindings) {
    root.register(binding);
  }
  await root.initialize();
  return root;
}
