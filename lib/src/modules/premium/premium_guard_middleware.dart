import 'package:orbital/orbital.dart';

import 'presentation/controller/membership_controller.dart';

/// Redirects non-members away from premium lounges (Flow 6).
final class PremiumGuard extends OrbitalMiddleware {
  const PremiumGuard({this.excludeUpsell = true});

  final bool excludeUpsell;

  @override
  bool appliesTo(OrbitalRouteContext context) =>
      !excludeUpsell || context.uri.path != '/premium/upsell';

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) {
    final membership = context.scope.get<MembershipController>();
    if (membership.isPremium) {
      return OrbitalMiddlewareResult.continueNavigation;
    }
    return OrbitalMiddlewareResult.redirect(Uri.parse('/premium/upsell'));
  }
}
