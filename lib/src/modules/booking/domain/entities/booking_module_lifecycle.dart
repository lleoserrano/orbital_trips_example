/// Observable module hook side effects for `/booking` (R06).
class BookingModuleLifecycle {
  var initCount = 0;
  var exitCount = 0;

  void onEnter() => initCount++;

  void onLeave() => exitCount++;
}
