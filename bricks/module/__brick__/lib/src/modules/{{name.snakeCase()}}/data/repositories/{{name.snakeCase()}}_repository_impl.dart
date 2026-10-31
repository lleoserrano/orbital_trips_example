import '../../../../application/rest/rest_client.dart';
import '../../domain/entities/{{name.snakeCase()}}.dart';
import '../../domain/repositories/{{name.snakeCase()}}_repository.dart';

class {{name.pascalCase()}}RepositoryImpl
    implements {{name.pascalCase()}}Repository {
  {{name.pascalCase()}}RepositoryImpl({required this._restClient});

  final RestClient _restClient;

  @override
  Future<{{name.pascalCase()}}> fetch() async {
    await _restClient.fakeRequest('/{{name.snakeCase()}}');
    return const {{name.pascalCase()}}(
      id: '1',
      name: '{{name.titleCase()}}',
    );
  }
}
