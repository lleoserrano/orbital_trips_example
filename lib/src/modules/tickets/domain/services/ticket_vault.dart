/// Verifies boarding-pass tokens for fictitious ticket ids (Flow 5).
abstract interface class TicketVault {
  bool verify(String ticketId, String? token);
}

/// Fixture rules for OB-PASS-* boarding links and wizard-issued tickets.
final class TicketVaultImpl implements TicketVault {
  const TicketVaultImpl();

  /// Valid QR token for the sample deep link (R38 / Flow 5).
  static const sampleDeepLinkToken = 's3cr3t-qr';

  static const _sampleDeepLinkTicketId = 'OB-PASS-LIS-QXN-0312';

  @override
  bool verify(String ticketId, String? token) {
    if (token == null || token.isEmpty) {
      return false;
    }
    if (ticketId == _sampleDeepLinkTicketId && token == sampleDeepLinkToken) {
      return true;
    }
    if (ticketId.startsWith('OB-PASS-') && token == 'orbit-board-$ticketId') {
      return true;
    }
    return false;
  }

  /// Token to open the boarding pass from an issued booking receipt.
  static String tokenForBookingId(String bookingId) =>
      'orbit-board-${boardingTicketIdForBooking(bookingId)}';

  static String boardingTicketIdForBooking(String bookingId) =>
      'OB-PASS-${bookingId.replaceFirst('OB-', '')}';
}
