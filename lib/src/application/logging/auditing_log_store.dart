import 'dart:collection';

/// Structured entry for scope/injector auditing.
class AuditingLogEntry {
  const AuditingLogEntry({
    required this.timestamp,
    required this.category,
    required this.name,
    required this.message,
    required this.details,
  });

  final DateTime timestamp;
  final String category;
  final String name;
  final String message;
  final Map<String, Object?> details;
}

/// In-memory ring buffer for scope factory auditing (no I/O).
class AuditingLogStore {
  AuditingLogStore({this.maxEntries = 500});

  final int maxEntries;
  final List<AuditingLogEntry> _entries = [];

  List<AuditingLogEntry> get entries => UnmodifiableListView(_entries);

  void log(
    String category,
    String message, {
    String name = 'event',
    Map<String, Object?> details = const {},
  }) {
    _entries.insert(
      0,
      AuditingLogEntry(
        timestamp: DateTime.now(),
        category: category,
        name: name,
        message: message,
        details: details,
      ),
    );
    if (_entries.length > maxEntries) {
      _entries.removeRange(maxEntries, _entries.length);
    }
  }

  void clear() => _entries.clear();
}

/// Shared store written by [AuditingScopeFactory] (tests read it directly).
final auditingLogStore = AuditingLogStore();
