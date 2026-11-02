import 'dart:async';

import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import 'domain/entities/ticket_request_context.dart';
import 'domain/services/ticket_vault.dart';

/// Validates the boarding token before the ticket page mounts (Flow 5).
final class TicketTokenMiddleware extends OrbitalMiddleware {
  const TicketTokenMiddleware();

  static const invalidMessage = 'Invalid or expired ticket';

  @override
  FutureOr<void> onBeforeRun(
    BuildContext context,
    OrbitalRouteContext routeContext,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Verifying boarding pass…'),
        duration: Duration(milliseconds: 400),
      ),
    );
  }

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) {
    final ticketId = context.pathParams['ticketId'];
    if (ticketId != null) {
      context.scope.get<TicketRequestContext>().activeTicketId = ticketId;
    }
    final token = context.queryParams['token'];
    final valid = context.scope.get<TicketVault>().verify(
      ticketId ?? '',
      token,
    );
    return valid
        ? OrbitalMiddlewareResult.continueNavigation
        : OrbitalMiddlewareResult.block(message: invalidMessage);
  }

  @override
  void onAfterRun(
    BuildContext context,
    OrbitalRouteContext routeContext,
    OrbitalMiddlewareResult result,
  ) {
    if (result.action == OrbitalMiddlewareAction.block) {
      ScaffoldMessenger.of(context).showMaterialBanner(
        MaterialBanner(
          content: Text(result.message ?? invalidMessage),
          actions: [
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              },
              child: const Text('Dismiss'),
            ),
          ],
        ),
      );
    }
  }
}
