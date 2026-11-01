import 'package:flutter/material.dart';

/// Shown above the tabs when the last branch navigation did not land
/// (`OrbitalShellState.switchError`), e.g. a link to a ticket that no
/// booking holds. The active tab stays where it was.
class ShellSwitchErrorBanner extends StatelessWidget {
  const ShellSwitchErrorBanner({required this.onDismiss, super.key});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: MaterialBanner(
        leading: const Icon(Icons.link_off_rounded),
        content: const Text(
          "We couldn't open that. The link may be out of date.",
        ),
        actions: [
          TextButton(onPressed: onDismiss, child: const Text('Dismiss')),
        ],
      ),
    );
  }
}
