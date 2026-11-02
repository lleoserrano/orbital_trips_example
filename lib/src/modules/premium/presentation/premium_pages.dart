import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/theme/app_spacing.dart';
import 'controller/membership_controller.dart';

Widget premiumLoungesBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return const PremiumLoungesPage();
}

Widget premiumLoungesDetailBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  final loungeId = routeContext.pathParams['loungeId'] ?? 'lounge';
  return PremiumLoungesDetailPage(loungeId: loungeId);
}

Widget premiumUpsellBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return const PremiumUpsellPage();
}

class PremiumLoungesPage extends StatelessWidget {
  const PremiumLoungesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final membership = context.getOrbital<MembershipController>();
    final plan = membership.state is MembershipActive
        ? (membership.state as MembershipActive).planLabel
        : 'Guest';
    return Scaffold(
      appBar: AppBar(title: const Text('Orbital+ lounges')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Text('Plan: $plan'),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Fictitious lounges at QXN Harbor and QXM Ridge — sample data only.',
          ),
          const SizedBox(height: AppSpacing.lg),
          ListTile(
            title: const Text('QXN Harbor lounge'),
            subtitle: const Text('Nova Arcadia terminal'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => context.pushNamed('/premium/lounges/qxn-harbor'),
          ),
          ListTile(
            title: const Text('QXM Ridge lounge'),
            subtitle: const Text('Meridian Spires mezzanine'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => context.pushNamed('/premium/lounges/qxm-ridge'),
          ),
        ],
      ),
    );
  }
}

class PremiumLoungesDetailPage extends StatelessWidget {
  const PremiumLoungesDetailPage({required this.loungeId, super.key});

  final String loungeId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lounge $loungeId')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Text(
            'Sample lounge amenities for $loungeId. Orbitair travelers only.',
          ),
          const SizedBox(height: AppSpacing.lg),
          // Flow 6: the membership lapses here; going back re-runs the guard.
          OutlinedButton(
            onPressed: context
                .getOrbital<MembershipController>()
                .expireMembership,
            child: const Text('Let membership expire (sample)'),
          ),
        ],
      ),
    );
  }
}

class PremiumUpsellPage extends StatelessWidget {
  const PremiumUpsellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final membership = context.getOrbital<MembershipController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Orbital+')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          const Text(
            'Unlock fictitious lounge access and priority boarding samples.',
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () {
              membership.enrollOrbitalPlus();
              context.pushReplacementNamed('/premium/lounges');
            },
            child: const Text('Join Orbital+ (sample)'),
          ),
        ],
      ),
    );
  }
}
