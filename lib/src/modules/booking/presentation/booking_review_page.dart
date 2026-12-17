import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../booking_module.dart';
import 'controller/booking_wizard_controller.dart';

Widget bookingReviewBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return const BookingReviewPage();
}

class BookingReviewPage extends StatelessWidget {
  const BookingReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<BookingWizardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review booking'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: controller.watch(
        (state) => switch (state) {
          BookingWizardReady(:final summary, :final passengerName) ||
          BookingWizardFinishing(
            :final summary,
            :final passengerName,
          ) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                summary.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('Traveler: $passengerName'),
              Text(
                'Locked price: €${(summary.priceEurCents / 100).toStringAsFixed(2)}',
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: state is BookingWizardFinishing
                    ? null
                    : () => finishBookingWizard(
                        context: context,
                        controller: controller,
                      ),
                child: const Text('Finish booking'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.orbitalRouterDelegate.popUntil(
                  (uri) => uri.path == '/booking/flight',
                ),
                child: const Text('Back to flight step'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => cancelBookingWizard(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
          BookingWizardError(:final message) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(message),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: controller.retryAfterError,
                child: const Text('Retry'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => cancelBookingWizard(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
