import 'package:orbital/orbital.dart';

import '../../domain/entities/explore.dart';
import '../../domain/usecases/explore_usecase.dart';

part 'explore_state.dart';

class ExploreController extends OrbitalLifecycle with StateMixin<ExploreState> {
  ExploreController({required this._useCase});

  final ExploreUseCase _useCase;

  @override
  void onInit() {
    emit(const ExploreInitial());
    load();
  }

  Future<void> load() async {
    emit(const ExploreLoading());
    try {
      final data = await _useCase();
      emit(ExploreSuccess(data));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }
}
