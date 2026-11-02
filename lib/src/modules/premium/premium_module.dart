import 'package:orbital/orbital.dart';

import '../../application/auth/auth_guard_middleware.dart';
import 'premium_guard_middleware.dart';
import 'presentation/premium_pages.dart';

/// Premium lounges with guard, upsell exclusion, and reactivation (Flow 6).
final premiumModule = OrbitalModule(
  path: '/premium',
  middlewares: const [AuthGuardMiddleware(), PremiumGuard()],
  reactivationPolicy: const OrbitalReactivationPolicy(
    rerunModuleMiddlewaresOnReactivate: true,
  ),
  routes: [
    OrbitalPageRoute(path: '/lounges', builder: premiumLoungesBuild),
    OrbitalPageRoute(
      path: '/lounges/:loungeId',
      builder: premiumLoungesDetailBuild,
    ),
    OrbitalPageRoute(path: '/upsell', builder: premiumUpsellBuild),
  ],
);
