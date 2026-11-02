import '../../../../application/rest/rest_client.dart';

/// Async module service that prepares fictitious QR signing material (C05).
final class TicketCrypto {
  TicketCrypto(this._restClient);

  final RestClient _restClient;
  String? _material;

  Future<void> warmUp() async {
    await _restClient.fakeRequest('/ticket-crypto');
    _material = 'orbit-signing-v1';
  }

  String qrPayloadFor(String ticketId) {
    final base = _material ?? 'pending';
    return '$base:$ticketId';
  }
}
