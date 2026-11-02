import 'dart:async';

import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import 'domain/entities/ticket_request_context.dart';
import 'domain/services/ticket_crypto.dart';
import 'domain/services/ticket_vault.dart';

/// Validates the boarding token, then warms [TicketCrypto] before the ticket
/// page mounts (Flow 5). Implementing [OrbitalAsyncMiddleware] makes the route
/// async, so its slide-up `asyncNavigationPageFactory` is used; a rejected
/// link never builds the crypto.
final class TicketTokenMiddleware extends OrbitalMiddleware
    implements OrbitalAsyncMiddleware {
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
  Future<OrbitalMiddlewareResult> run(OrbitalRouteContext context) async {
    final ticketId = context.pathParams['ticketId']!;
    final token = context.queryParams['token'];
    if (!context.scope.get<TicketVault>().verify(ticketId, token)) {
      return OrbitalMiddlewareResult.block(message: invalidMessage);
    }
    context.scope.get<TicketRequestContext>().activeTicketId = ticketId;
    await context.scope.getAsync<TicketCrypto>();
    return OrbitalMiddlewareResult.continueNavigation;
  }

  @override
  void onAfterRun(
    BuildContext context,
    OrbitalRouteContext routeContext,
    OrbitalMiddlewareResult result,
  ) {
    if (result.action == OrbitalMiddlewareAction.block) {
      // clearSnackBars alone plays the current snackbar's 250ms exit first, and
      // the new one waits in the queue; remove it so the message starts now.
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.message!)));
      _redactBlockedUri(context.orbitalRouterDelegate);
    }
  }

  /// The engine records the raw URI in `lastBlocked` after this middleware
  /// returns, so swap it for a tokenless one when that navigation ends.
  void _redactBlockedUri(OrbitalRouterDelegate delegate) {
    final engine = delegate.engine;
    void redact() {
      if (engine.isNavigating) return;
      engine.removeListener(redact);
      if (engine.lastBlocked case OrbitalNavigationBlockedException(
        :final uri,
      )) {
        engine.lastBlocked = OrbitalNavigationBlockedException(
          uri: Uri(path: uri.path),
        );
      }
    }

    engine.addListener(redact);
  }
}
