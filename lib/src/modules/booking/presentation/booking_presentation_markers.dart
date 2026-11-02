import 'package:flutter/material.dart';

/// Visible marker for presentation precedence tests (R23).
class BookingPresentationMarker extends InheritedWidget {
  const BookingPresentationMarker({
    required this.label,
    required super.child,
    super.key,
  });

  final String label;

  static BookingPresentationMarker? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<BookingPresentationMarker>();
  }

  @override
  bool updateShouldNotify(BookingPresentationMarker oldWidget) {
    return label != oldWidget.label;
  }
}

Widget wrapBookingPresentationMarker(String label, Widget child) {
  return BookingPresentationMarker(label: label, child: child);
}
