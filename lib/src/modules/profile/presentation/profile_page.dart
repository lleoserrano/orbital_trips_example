import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/auth/app_shell_controller.dart';
import '../../../application/auth/auth_session_controller.dart';
import '../../../application/navigation/root_navigation.dart';
import '../../../application/ui/ui_blocker_controller.dart';
import '../../../application/widgets/bottom_navigation_reselect.dart';
import '../../../application/widgets/error_retry_view.dart';
import '../../../application/widgets/tab_placeholder_view.dart';
import '../../../application/widgets/skeletons/skeleton_profile.dart';
import '../domain/entities/premium_perks.dart';
import 'controller/profile_controller.dart';

Widget profileBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return const _ProfilePage();
}

class _ProfilePage extends StatefulWidget {
  const _ProfilePage();

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  /// Signs out of the in-memory session, tears down the shell branches
  /// (their scopes belong to the signed-in traveler) and lands on `/auth`
  /// (shell logout: `pushNamedAndRemoveAll` alone would leave the branch
  /// scopes alive until the shell unmounts).
  ///
  /// The root delegate is captured first: this page lives inside a branch,
  /// so `disposeBranches()` unmounts its context before navigation.
  Future<void> _signOut() async {
    uiBlocker.show();
    try {
      final navigateRoot = context.getOrbital<RootNavigator>();
      context.getOrbital<AuthSessionController>().logout();
      final shell = context.getOrbital<AppShellController>().currentShell;
      if (shell != null) {
        await shell.disposeBranches();
      }
      await navigateRoot('/auth');
    } finally {
      uiBlocker.hide();
    }
  }

  static int _createdTabs(OrbitalShellState shell) => [
    for (var i = 0; i < shell.branchCount; i++) i,
  ].where(shell.isBranchCreated).length;

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<ProfileController>();
    final shell = OrbitalShellContext.maybeOf(context);
    final perks = context.orbitalScope.getOrNull<PremiumPerks>();

    return PrimaryScrollController(
      controller: BottomNavigationReselect.profileScrollController,
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: controller.watch(
          (state) => switch (state) {
            ProfileLoading() || ProfileInitial() => const SkeletonProfile(),
            ProfileSuccess(:final data) => TabPlaceholderView(
              icon: Icons.person_outline_rounded,
              headline: data.name,
              message: 'Settings and preferences for this sample traveler.',
              scrollController:
                  BottomNavigationReselect.profileScrollController,
              actions: [
                if (shell != null) ...[
                  // The shell creates every branch at mount
                  // (eagerBranches), so all tabs count here before the
                  // traveler opens any of them.
                  Text(
                    'Tabs created: ${_createdTabs(shell)} of ${shell.branchCount}',
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  perks == null
                      ? 'Premium perks: not enrolled'
                      : 'Premium perks: ${perks.loungeAccessLabel}',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.pushNamed('/profile/settings'),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Settings'),
                ),
                const SizedBox(height: 12),
                if (kDebugMode) ...[
                  OutlinedButton.icon(
                    onPressed: () => context.pushNamed('/lab'),
                    icon: const Icon(Icons.science_outlined),
                    label: const Text('Open Lab'),
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton.icon(
                  onPressed: () => context.pushNamed('/premium/lounges'),
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: const Text('Orbital+ lounges'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign out'),
                ),
              ],
            ),
            ProfileError() => Column(
              children: [
                Expanded(
                  child: ErrorRetryView(
                    message:
                        'We couldn\'t load your profile. Check your connection '
                        'and try again.',
                    onRetry: controller.load,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    perks == null
                        ? 'Premium perks: not enrolled'
                        : 'Premium perks: ${perks.loungeAccessLabel}',
                  ),
                ),
              ],
            ),
          },
        ),
      ),
    );
  }
}
