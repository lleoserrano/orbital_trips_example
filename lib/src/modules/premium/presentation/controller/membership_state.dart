part of 'membership_controller.dart';

sealed class MembershipState {
  const MembershipState();
}

final class MembershipInactive extends MembershipState {
  const MembershipInactive();
}

final class MembershipActive extends MembershipState {
  const MembershipActive({required this.planLabel});

  final String planLabel;
}
