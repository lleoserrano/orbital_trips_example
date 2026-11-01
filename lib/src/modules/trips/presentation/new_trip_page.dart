import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

Widget newTripBuild(BuildContext context, OrbitalRouteContext routeContext) {
  return Scaffold(
    appBar: AppBar(title: const Text('New trip')),
    body: const Center(
      child: Text('Start a fictitious trip — wizard arrives in a later phase.'),
    ),
  );
}
