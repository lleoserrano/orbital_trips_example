import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';

void main() {
  const vault = TicketVaultImpl();

  test('sample deep link token verifies for OB-PASS-LIS-QXN-0312', () {
    expect(
      vault.verify('OB-PASS-LIS-QXN-0312', TicketVaultImpl.sampleDeepLinkToken),
      isTrue,
    );
    expect(vault.verify('OB-PASS-LIS-QXN-0312', 'wrong'), isFalse);
  });

  test('booking-derived tokens verify for wizard ids', () {
    const bookingId = 'OB-QXN-QXM-1104';
    final boardingId = TicketVaultImpl.boardingTicketIdForBooking(bookingId);
    final token = TicketVaultImpl.tokenForBookingId(bookingId);
    expect(boardingId, 'OB-PASS-QXN-QXM-1104');
    expect(vault.verify(boardingId, token), isTrue);
  });
}
