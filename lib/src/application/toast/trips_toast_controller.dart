import 'package:flutter/widgets.dart';

enum TripsToastKind { success, info, error }

@immutable
class TripsToast {
  const TripsToast({required this.message, required this.kind, this.icon});

  final String message;
  final TripsToastKind kind;
  final IconData? icon;
}

/// Transient messages above the routed page (offline errors, sync failures).
class TripsToastController extends ChangeNotifier {
  TripsToastController({this.maxVisible = 3, this.duration = _defaultDuration});

  static const _defaultDuration = Duration(seconds: 3);

  final int maxVisible;
  final Duration duration;

  final List<TripsToast> _toasts = [];
  bool _disposed = false;

  List<TripsToast> get toasts => List.unmodifiable(_toasts);

  void show(TripsToast toast) {
    if (_disposed) return;
    _toasts.add(toast);
    if (_toasts.length > maxVisible) {
      _toasts.removeAt(0);
    }
    notifyListeners();
    Future<void>.delayed(duration, () => dismiss(toast));
  }

  void dismiss(TripsToast toast) {
    if (_disposed) return;
    if (_toasts.remove(toast)) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _toasts.clear();
    super.dispose();
  }
}

final tripsToastController = TripsToastController();
