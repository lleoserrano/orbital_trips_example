import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

void main() {
  test('R38 resolveTripsInitialUri maps orbitaltrips scheme to app path', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(
      AppRouter.resolveTripsInitialUri(
        platformRouteName:
            'orbitaltrips:///tickets/OB-PASS-LIS-QXN-0312?token=s3cr3t-qr',
      ),
      Uri.parse('/tickets/OB-PASS-LIS-QXN-0312?token=s3cr3t-qr'),
    );
  });

  test('R38 Android manifest registers orbitaltrips VIEW intent', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    final text = manifest.readAsStringSync();
    expect(text, contains('android:scheme="orbitaltrips"'));
    expect(text, contains('android.intent.action.VIEW'));
  });

  test('R38 iOS Info.plist registers orbitaltrips URL scheme', () {
    final plist = File('ios/Runner/Info.plist');
    final text = plist.readAsStringSync();
    expect(text, contains('CFBundleURLSchemes'));
    expect(text, contains('<string>orbitaltrips</string>'));
  });
}
