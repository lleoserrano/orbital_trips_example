import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/bookings/domain/entities/bookings.dart';
import 'package:orbital_trips_example/src/modules/bookings/domain/usecases/bookings_usecase.dart';
import 'package:orbital_trips_example/src/modules/bookings/presentation/controller/bookings_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trips_list_controller.dart';

void main() {
  test('S04 BookingsController listen fireImmediately mirrors trip title', () {
    final trips = TripsListController(useCase: _NoOpTripsUseCase());
    trips.emit(
      const TripsListSuccess([
        TripSummary(
          id: 'lis-qxm-2027',
          title: 'Lisbon → Spires',
          dateLabel: 'Mar',
          legCodes: ['LIS', 'QXM'],
        ),
      ], selectedTripId: 'lis-qxm-2027'),
    );
    final bookings = BookingsController(useCase: _NoOpBookingsUseCase());
    bookings.wireTripsList(trips);
    expect(bookings.linkedTripTitle, 'Lisbon → Spires');
  });
}

class _NoOpTripsUseCase extends TripsUseCase {
  _NoOpTripsUseCase() : super(repository: _NoOpTripsRepo());
}

class _NoOpTripsRepo implements TripsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoOpBookingsUseCase implements BookingsUseCase {
  @override
  Future<Bookings> call() async =>
      const Bookings(id: 'b', name: 'n', tickets: []);
}
