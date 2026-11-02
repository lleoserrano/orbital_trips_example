import 'dart:async';

import 'package:orbital/orbital.dart';

import '../../domain/services/ticket_crypto.dart';

part 'ticket_state.dart';

/// Boarding-pass controller: refreshes the QR on ready and on a timer (C10/C11).
final class TicketController extends OrbitalLifecycle
    with StateMixin<TicketState> {
  TicketController({required this.ticketId, required this._crypto});

  final String ticketId;
  final TicketCrypto _crypto;

  static const refreshInterval = Duration(seconds: 30);

  @override
  void onInit() {
    emit(const TicketInitial());
  }

  // Synchronous on purpose: a Future here would keep the binding "not ready"
  // for the page. TicketTokenMiddleware already resolved the crypto.
  @override
  void onReady() {
    _refresh();
    final timer = Timer.periodic(refreshInterval, (_) => _refresh());
    addDisposer(timer.cancel);
  }

  void _refresh() {
    emit(
      TicketReady(
        qrPayload: _crypto.qrPayloadFor(ticketId),
        refreshedAt: DateTime.now(),
      ),
    );
  }
}
