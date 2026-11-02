import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../booking_module.dart';
import '../domain/entities/trip_summary.dart';
import 'controller/booking_wizard_controller.dart';

Widget bookingFlightBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return BookingFlightPage(routeContext: routeContext);
}

class BookingFlightPage extends StatefulWidget {
  const BookingFlightPage({required this.routeContext, super.key});

  final OrbitalRouteContext routeContext;

  @override
  State<BookingFlightPage> createState() => _BookingFlightPageState();
}

class _BookingFlightPageState extends State<BookingFlightPage> {
  final _nameController = TextEditingController();
  var _started = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final summary = widget.routeContext.arguments as TripSummary?;
      if (summary != null) {
        context.getOrbital<BookingWizardController>().startFromSummary(summary);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<BookingWizardController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book flight'),
        leading: IconButton(
          tooltip: 'Cancel',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => cancelBookingWizard(context),
        ),
      ),
      body: controller.watch(
        (state) => switch (state) {
          BookingWizardReady(:final summary) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                summary.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('${summary.routeLabel} · ${summary.flightNumber}'),
              const SizedBox(height: 16),
              TextField(
                key: const Key('booking_traveler_name'),
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Traveler name'),
                onChanged: controller.updatePassengerName,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: controller.passengerName.isEmpty
                    ? null
                    : () => context.pushNamed('/booking/review'),
                child: const Text('Continue to review'),
              ),
            ],
          ),
          BookingWizardInitial() => const Center(
            child: Text('Waiting for trip summary…'),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
