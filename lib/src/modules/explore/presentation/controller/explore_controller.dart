import 'package:orbital/orbital.dart';

import '../../domain/entities/explore.dart';
import '../../domain/usecases/explore_usecase.dart';

part 'explore_state.dart';

class ExploreController extends OrbitalLifecycle with StateMixin<ExploreState> {
  ExploreController({required this._useCase});

  final ExploreUseCase _useCase;
  List<String> _activeTags = const [];

  List<String> get activeTags => _activeTags;

  @override
  void onInit() {
    emit(const ExploreInitial());
    load();
  }

  void applyTags(List<String> tags) {
    _activeTags = List.unmodifiable(tags);
    final current = state;
    if (current is ExploreSuccess) {
      emit(ExploreSuccess(current.data, activeTags: _activeTags));
    }
  }

  Future<void> load() async {
    emit(const ExploreLoading());
    try {
      final data = await _useCase();
      emit(ExploreSuccess(data, activeTags: _activeTags));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }
}
