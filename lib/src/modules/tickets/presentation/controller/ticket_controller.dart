import 'dart:async';

import 'package:orbital/orbital.dart';

import '../../domain/services/ticket_crypto.dart';

part 'ticket_state.dart';

/// Boarding-pass controller: refreshes the QR on ready and on a timer (C10/C11).
final class TicketController extends OrbitalLifecycle
    with StateMixin<TicketState> {
  TicketController({
    required this.ticketId,
    required Future<TicketCrypto> cryptoFuture,
  }) : _cryptoFuture = cryptoFuture;

  final String ticketId;
  final Future<TicketCrypto> _cryptoFuture;

  Timer? _refreshTimer;
  static const refreshInterval = Duration(seconds: 30);

  @override
  void onInit() {
    emit(const TicketInitial());
  }

  @override
  Future<void> onReady() async {
    final crypto = await _cryptoFuture;
    await _refresh(crypto);
    _refreshTimer = Timer.periodic(refreshInterval, (_) async {
      await _refresh(crypto);
    });
    addDisposer(_refreshTimer!.cancel);
  }

  Future<void> _refresh(TicketCrypto crypto) async {
    await Future<void>.delayed(Duration.zero);
    if (isDisposed) {
      return;
    }
    emit(
      TicketReady(
        qrPayload: crypto.qrPayloadFor(ticketId),
        refreshedAt: DateTime.now(),
      ),
    );
  }
}
