import 'package:orbital/orbital.dart';

import '../../domain/entities/offline_quote_cache.dart';
import '../../domain/entities/quote_request.dart';
import '../../domain/entities/trip_summary.dart';
import '../../domain/usecases/booking_usecase.dart';

part 'booking_wizard_state.dart';

/// Module-scoped wizard state: survives forward/back between `/booking/*`
/// steps and is disposed with the module scope.
final class BookingWizardController extends OrbitalLifecycle
    with StateMixin<BookingWizardState> {
  BookingWizardController({required this._useCase, required this._quoteCache});

  final BookingUseCase _useCase;
  final OfflineQuoteCache _quoteCache;

  TripSummary? _summary;
  String _passengerName = '';
  int _loadGeneration = 0;

  TripSummary? get summary => _summary;
  String get passengerName => _passengerName;

  @override
  void onInit() {
    emit(BookingWizardInitial());
  }

  void startFromSummary(TripSummary summary) {
    _summary = summary;
    _passengerName = '';
    emit(BookingWizardReady(summary: summary, passengerName: ''));
  }

  void updatePassengerName(String value) {
    _passengerName = value;
    final current = _summary;
    if (current == null) {
      return;
    }
    emit(BookingWizardReady(summary: current, passengerName: value));
  }

  void cacheQuote(QuoteRequest request) {
    final snapshot = QuoteSnapshot(
      tripId: request.tripId,
      priceEurCents: request.priceEurCents,
      passengerName: _passengerName,
    );
    _quoteCache.store(snapshot);
  }

  Future<String> finishBooking() async {
    final summary = _summary;
    if (summary == null || _passengerName.isEmpty) {
      throw StateError('Wizard incomplete');
    }
    emit(
      BookingWizardFinishing(summary: summary, passengerName: _passengerName),
    );
    final generation = ++_loadGeneration;
    final id = await _useCase.finish(
      summary: summary,
      passengerName: _passengerName,
      priceEurCents: summary.priceEurCents,
    );
    if (!isDisposed && generation == _loadGeneration) {
      emit(BookingWizardReady(summary: summary, passengerName: _passengerName));
    }
    return id;
  }

  /// Simulates a slow repository response that completes after the wizard
  /// scope is gone (S05).
  Future<void> runLateFinishForTest() async {
    final summary = _summary;
    if (summary == null) {
      return;
    }
    emit(
      BookingWizardFinishing(summary: summary, passengerName: _passengerName),
    );
    final generation = ++_loadGeneration;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!isDisposed && generation == _loadGeneration) {
      emit(BookingWizardReady(summary: summary, passengerName: _passengerName));
    }
  }

  Future<void> failFinishForTest() async {
    emit(BookingWizardError('Price lock failed'));
  }
}
