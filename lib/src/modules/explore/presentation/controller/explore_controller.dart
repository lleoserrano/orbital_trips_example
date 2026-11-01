import 'package:orbital/orbital.dart';

import '../../domain/entities/explore.dart';
import '../../domain/usecases/explore_usecase.dart';
import 'explore_filters.dart';

part 'explore_state.dart';

class ExploreController extends OrbitalLifecycle with StateMixin<ExploreState> {
  ExploreController({required this._useCase, ExploreFilters? filters})
    : _filters = filters ?? ExploreFilters();

  final ExploreUseCase _useCase;
  final ExploreFilters _filters;

  List<String> get activeTags => _filters.tags;

  @override
  void onInit() {
    emit(const ExploreInitial());
    load();
  }

  void applyTags(List<String> tags) {
    _filters.tags = List.unmodifiable(tags);
    final current = state;
    if (current is ExploreSuccess) {
      emit(ExploreSuccess(current.data, activeTags: activeTags));
    }
  }

  Future<void> load() async {
    emit(const ExploreLoading());
    try {
      final data = await _useCase();
      emit(ExploreSuccess(data, activeTags: activeTags));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }
}
