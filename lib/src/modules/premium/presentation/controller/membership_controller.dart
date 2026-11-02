import 'package:orbital/orbital.dart';

part 'membership_state.dart';

/// Fictitious Orbital+ membership used by [PremiumGuard] (Flow 6).
final class MembershipController extends OrbitalLifecycle
    with StateMixin<MembershipState> {
  @override
  void onInit() {
    emit(const MembershipInactive());
  }

  bool get isPremium => state is MembershipActive;

  void enrollOrbitalPlus() {
    emit(const MembershipActive(planLabel: 'Orbital+'));
  }

  void expireMembership() {
    emit(const MembershipInactive());
  }
}
