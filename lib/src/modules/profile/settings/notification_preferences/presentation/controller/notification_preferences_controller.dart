import 'package:orbital/orbital.dart';
import 'package:orbital_state/orbital_state.dart';

import '../../domain/entities/notification_preferences.dart';
import '../../domain/usecases/notification_preferences_usecase.dart';

part 'notification_preferences_state.dart';

class NotificationPreferencesController extends OrbitalLifecycle
    with StateMixin<NotificationPreferencesState> {
  NotificationPreferencesController({
    required NotificationPreferencesUseCase useCase,
  }) : _useCase = useCase;

  final NotificationPreferencesUseCase _useCase;

  @override
  void onInit() {
    super.onInit();
    emit(const NotificationPreferencesInitial());
    load();
  }

  Future<void> load() async {
    emit(const NotificationPreferencesLoading());
    try {
      final preferences = await _useCase.load();
      emit(NotificationPreferencesSuccess(preferences));
    } catch (error) {
      emit(NotificationPreferencesError('$error'));
    }
  }

  Future<void> toggleTripReminders(bool value) async {
    final current = state;
    if (current is! NotificationPreferencesSuccess) return;
    final next = current.preferences.copyWith(tripReminders: value);
    emit(NotificationPreferencesSuccess(next));
    await _useCase.save(next);
  }

  Future<void> toggleExploreHighlights(bool value) async {
    final current = state;
    if (current is! NotificationPreferencesSuccess) return;
    final next = current.preferences.copyWith(exploreHighlights: value);
    emit(NotificationPreferencesSuccess(next));
    await _useCase.save(next);
  }
}
