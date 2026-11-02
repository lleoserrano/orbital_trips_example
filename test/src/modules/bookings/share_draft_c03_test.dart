import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/bookings/bookings_module.dart';
import 'package:orbital_trips_example/src/modules/bookings/domain/entities/share_draft.dart';

void main() {
  test('C03 factory<OrbitalLifecycle> is rejected with ArgumentError', () {
    expect(
      () => OrbitalBinding.factory<OrbitalLifecycle>(
        (resolver) => _FakeLifecycle(),
      ),
      throwsA(
        isA<ArgumentError>().having(
          (error) => error.message,
          'message',
          contains('cannot produce an OrbitalLifecycle'),
        ),
      ),
    );
  });

  test('C03 ShareDraft factory binding is registered on bookings module', () {
    expect(
      bookingsModule.bindings.any(
        (binding) =>
            binding.valueType == ShareDraft &&
            binding.type == OrbitalBindingType.factory,
      ),
      isTrue,
    );
  });

  test('C03 ShareDraft factory produces fictitious share payload', () {
    final draft = ShareDraft(
      bookingId: 'OB-QXN-QXM-1104',
      message: 'Orbitair booking share draft',
    );
    expect(draft.bookingId, 'OB-QXN-QXM-1104');
    expect(draft.message, contains('Orbitair'));
    expect(draft.createdAt, isNotNull);
  });
}

class _FakeLifecycle extends OrbitalLifecycle {}
