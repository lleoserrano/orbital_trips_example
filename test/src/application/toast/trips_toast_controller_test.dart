import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/toast/trips_toast_controller.dart';

void main() {
  test('C24 TripsToastController evicts oldest toast beyond maxVisible', () {
    final controller = TripsToastController(
      maxVisible: 2,
      duration: const Duration(hours: 1),
    );
    addTearDown(controller.dispose);

    controller.show(const TripsToast(message: 'a', kind: TripsToastKind.info));
    controller.show(const TripsToast(message: 'b', kind: TripsToastKind.info));
    controller.show(const TripsToast(message: 'c', kind: TripsToastKind.info));

    expect(controller.toasts.length, 2);
    expect(controller.toasts.first.message, 'b');
    expect(controller.toasts.last.message, 'c');
  });

  test('C24 TripsToastController ignores show and dismiss after dispose', () {
    final controller = TripsToastController(duration: const Duration(hours: 1));
    controller.dispose();

    controller.show(
      const TripsToast(message: 'late', kind: TripsToastKind.error),
    );
    expect(controller.toasts, isEmpty);
  });
}
