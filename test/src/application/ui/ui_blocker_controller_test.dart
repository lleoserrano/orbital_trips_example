import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';

void main() {
  test('blocked starts false', () {
    final controller = UiBlockerController();
    expect(controller.blocked, isFalse);
  });

  test('UI blocker controller stack counter', () {
    final controller = UiBlockerController();
    controller.show();
    controller.show();
    expect(controller.blocked, isTrue);
    controller.hide();
    expect(controller.blocked, isTrue);
    controller.hide();
    expect(controller.blocked, isFalse);
  });

  test('notifies listeners on change', () {
    final controller = UiBlockerController();
    var notified = 0;
    controller.addListener(() => notified++);
    controller.show();
    controller.hide();
    expect(notified, 2);
  });

  test('hide without show keeps counter at zero', () {
    final controller = UiBlockerController();
    controller.hide();
    expect(controller.blocked, isFalse);
  });
}
