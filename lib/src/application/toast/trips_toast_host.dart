import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'trips_toast_controller.dart';

class TripsToastOverlay extends StatelessWidget {
  const TripsToastOverlay({required this.controller, super.key});

  final TripsToastController controller;

  static const _toastHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final toasts = controller.toasts;
        return Stack(
          children: [
            for (var i = 0; i < toasts.length; i++)
              Positioned(
                top:
                    MediaQuery.viewPaddingOf(context).top +
                    AppSpacing.xs +
                    (i * _toastHeight),
                left: AppSpacing.md,
                right: AppSpacing.md,
                child: _ToastCard(
                  toast: toasts[i],
                  onDismiss: () => controller.dismiss(toasts[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.toast, required this.onDismiss});

  final TripsToast toast;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (color, defaultIcon) = switch (toast.kind) {
      TripsToastKind.success => (colorScheme.primary, Icons.check_circle),
      TripsToastKind.info => (colorScheme.primary, Icons.info_outline),
      TripsToastKind.error => (colorScheme.error, Icons.wifi_off_rounded),
    };

    return Material(
      color: colorScheme.surface,
      elevation: 4,
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      child: InkWell(
        onTap: onDismiss,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(toast.icon ?? defaultIcon, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  toast.message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
