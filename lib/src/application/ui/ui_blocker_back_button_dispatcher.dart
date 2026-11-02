import 'package:flutter/widgets.dart';

import 'ui_blocker_controller.dart';

/// Consumes system back while [UiBlockerController.blocked] is true.
final class UiBlockerBackButtonDispatcher extends RootBackButtonDispatcher {
  UiBlockerBackButtonDispatcher(this._controller);

  final UiBlockerController _controller;

  @override
  Future<bool> didPopRoute() async {
    if (_controller.blocked) {
      return true;
    }
    return super.didPopRoute();
  }
}

/// Shared dispatcher wired into [MaterialApp.router] in production and tests.
final uiBlockerBackButtonDispatcher = UiBlockerBackButtonDispatcher(uiBlocker);
