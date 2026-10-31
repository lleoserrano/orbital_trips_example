import 'package:orbital/orbital.dart';

import '../../domain/entities/{{name.snakeCase()}}.dart';
import '../../domain/usecases/{{name.snakeCase()}}_usecase.dart';

part '{{name.snakeCase()}}_state.dart';

class {{name.pascalCase()}}Controller extends OrbitalLifecycle
    with StateMixin<{{name.pascalCase()}}State> {
  {{name.pascalCase()}}Controller({required this._useCase});

  final {{name.pascalCase()}}UseCase _useCase;

  @override
  void onInit() {
    emit(const {{name.pascalCase()}}Initial());
    load();
  }

  Future<void> load() async {
    emit(const {{name.pascalCase()}}Loading());
    try {
      final data = await _useCase();
      emit({{name.pascalCase()}}Success(data));
    } catch (e) {
      emit({{name.pascalCase()}}Error(e.toString()));
    }
  }
}
