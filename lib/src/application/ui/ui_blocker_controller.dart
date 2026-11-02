import 'package:flutter/foundation.dart';

/// Global interaction lock: an invisible barrier that blocks taps and system
/// back while critical work runs (confirm booking, price lock, etc.).
///
/// Stack-counted: [show] increments and [hide] decrements — concurrent critical
/// sections must each pair show/hide so one finishing early does not unblock
/// the UI for the others.
class UiBlockerController extends ChangeNotifier {
  int _count = 0;

  bool get blocked => _count > 0;

  void show() {
    _count++;
    notifyListeners();
  }

  void hide() {
    if (_count == 0) {
      return;
    }
    _count--;
    notifyListeners();
  }
}

/// App-wide UI blocker: controllers and pages call [show]/[hide] on this
/// instance while work that must not be interrupted is in flight.
final uiBlocker = UiBlockerController();
