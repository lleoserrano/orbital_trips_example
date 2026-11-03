import 'package:orbital/orbital.dart';
import 'package:orbital_state/orbital_state.dart';

import '../../domain/entities/privacy_log_settings.dart';
import '../../domain/usecases/privacy_usecase.dart';

part 'privacy_state.dart';

class PrivacyController extends OrbitalLifecycle with StateMixin<PrivacyState> {
  PrivacyController({required PrivacyUseCase useCase}) : _useCase = useCase;

  final PrivacyUseCase _useCase;

  @override
  void onInit() {
    super.onInit();
    emit(const PrivacyInitial());
    load();
  }

  Future<void> load() async {
    emit(const PrivacyLoading());
    try {
      final settings = await _useCase.load();
      emit(PrivacySuccess(settings));
    } catch (error) {
      emit(PrivacyError('$error'));
    }
  }

  Future<void> applyPreset(OrbitalLoggerPreset preset) async {
    final current = state;
    if (current is! PrivacySuccess) return;
    final next = PrivacyLogSettings(
      preset: preset,
      categories: OrbitalLoggerConfig.fromPreset(preset).categories,
    );
    emit(PrivacySuccess(next));
    await _useCase.save(next);
  }

  Future<void> toggleCategory(OrbitalLogCategory category, bool enabled) async {
    final current = state;
    if (current is! PrivacySuccess) return;
    final toggled = current.settings.copyWith(
      routeLifecycle: category == OrbitalLogCategory.routeLifecycle
          ? enabled
          : null,
      moduleLifecycle: category == OrbitalLogCategory.moduleLifecycle
          ? enabled
          : null,
      middlewareLifecycle: category == OrbitalLogCategory.middlewareLifecycle
          ? enabled
          : null,
      failures: category == OrbitalLogCategory.failures ? enabled : null,
    );
    final next = toggled.copyWith(preset: OrbitalLoggerPreset.custom);
    emit(PrivacySuccess(next));
    await _useCase.save(next);
  }
}
