/// Sample notification toggles for the settings subtree.
class NotificationPreferences {
  const NotificationPreferences({
    required this.tripReminders,
    required this.exploreHighlights,
  });

  final bool tripReminders;
  final bool exploreHighlights;

  NotificationPreferences copyWith({
    bool? tripReminders,
    bool? exploreHighlights,
  }) => NotificationPreferences(
    tripReminders: tripReminders ?? this.tripReminders,
    exploreHighlights: exploreHighlights ?? this.exploreHighlights,
  );
}
