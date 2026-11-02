import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';

void main() {
  const vault = TicketVaultImpl();
  const sampleTicketId = 'OB-PASS-QXX-QXN-0312';

  test('sample deep link token verifies for OB-PASS-QXX-QXN-0312', () {
    expect(
      vault.verify(sampleTicketId, TicketVaultImpl.sampleDeepLinkToken),
      isTrue,
    );
    expect(vault.verify(sampleTicketId, 'wrong'), isFalse);
  });

  test('R16 null and empty query tokens are rejected', () {
    expect(vault.verify(sampleTicketId, null), isFalse);
    expect(vault.verify(sampleTicketId, ''), isFalse);
  });

  test('R16 orbit-board token for another ticket is rejected', () {
    const otherBookingId = 'OB-QXN-QXM-1104';
    final otherToken = TicketVaultImpl.tokenForBookingId(otherBookingId);
    expect(vault.verify(sampleTicketId, otherToken), isFalse);
  });

  test('booking-derived tokens verify for wizard ids', () {
    const bookingId = 'OB-QXN-QXM-1104';
    final boardingId = TicketVaultImpl.boardingTicketIdForBooking(bookingId);
    final token = TicketVaultImpl.tokenForBookingId(bookingId);
    expect(boardingId, 'OB-PASS-QXN-QXM-1104');
    expect(vault.verify(boardingId, token), isTrue);
  });
}
