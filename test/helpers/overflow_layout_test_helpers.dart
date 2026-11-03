import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const overflowPortrait = Size(390, 844);
const overflowLandscape = Size(844, 390);

const overflowTestViews = [
  (overflowPortrait, 1.0),
  (overflowPortrait, 2.0),
  (overflowLandscape, 1.0),
  (overflowLandscape, 2.0),
];

String describeOverflowView(Size size, double textScale) =>
    '${size.width.toInt()}x${size.height.toInt()} at ${textScale}x text';

void useOverflowTestView(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<List<String>> captureLayoutErrors(Future<void> Function() body) async {
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.library == 'rendering library') {
      errors.add(details.exceptionAsString());
    } else {
      original?.call(details);
    }
  };
  try {
    await body();
  } finally {
    FlutterError.onError = original;
  }
  return errors;
}
