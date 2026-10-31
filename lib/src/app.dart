import 'package:flutter/material.dart';

import 'application/router/app_router.dart';
import 'application/theme/app_theme.dart';

class OrbitalTripsApp extends StatelessWidget {
  const OrbitalTripsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Orbital Trips',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: AppRouter.tripsRouter,
    );
  }
}
