import '../entities/{{name.snakeCase()}}.dart';
import '../repositories/{{name.snakeCase()}}_repository.dart';

class {{name.pascalCase()}}UseCase {
  {{name.pascalCase()}}UseCase({required this._repository});

  final {{name.pascalCase()}}Repository _repository;

  Future<{{name.pascalCase()}}> call() => _repository.fetch();
}
