/// Share payload produced by a keyed factory on the bookings module (C03).
class ShareDraft {
  ShareDraft({required this.bookingId, required this.message})
    : createdAt = DateTime.now();

  final String bookingId;
  final String message;
  final DateTime createdAt;
}
