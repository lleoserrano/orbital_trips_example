import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'R50 manifest opts out of predictive back so system back reaches the router',
    () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();

      expect(
        manifest,
        contains('android:enableOnBackInvokedCallback="false"'),
      );
    },
  );
}
