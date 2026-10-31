import 'package:orbital/orbital.dart';

import 'presentation/onboarding_page.dart';

final onboardingModule = OrbitalModule(
  path: '/onboarding',
  routes: [OrbitalPageRoute(path: '/', builder: onboardingBuild)],
);
