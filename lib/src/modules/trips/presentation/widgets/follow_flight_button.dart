import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../domain/services/flight_watcher.dart';

/// Registers a keyed [FlightWatcher] at runtime (C13/C15).
class FollowFlightButton extends StatefulWidget {
  const FollowFlightButton({required this.flightNumber, super.key});

  final String flightNumber;

  @override
  State<FollowFlightButton> createState() => _FollowFlightButtonState();
}

class _FollowFlightButtonState extends State<FollowFlightButton> {
  String? _message;

  void _follow() {
    final scope = context.orbitalScope;
    try {
      scope.register(
        OrbitalBinding.singleton<FlightWatcher>(
          (_) => FlightWatcher(flightNumber: widget.flightNumber)..follow(),
          key: OrbitalKey(widget.flightNumber),
        ),
      );
      setState(() => _message = 'Following ${widget.flightNumber}');
    } on OrbitalDuplicateBindingException {
      setState(() => _message = 'Already following ${widget.flightNumber}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: _follow,
          child: Text('Follow flight ${widget.flightNumber}'),
        ),
        if (_message != null) Text(_message!),
      ],
    );
  }
}
