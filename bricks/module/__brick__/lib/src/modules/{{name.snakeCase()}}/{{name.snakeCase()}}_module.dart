import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'data/repositories/{{name.snakeCase()}}_repository_impl.dart';
import 'domain/repositories/{{name.snakeCase()}}_repository.dart';
import 'domain/usecases/{{name.snakeCase()}}_usecase.dart';
import 'presentation/controller/{{name.snakeCase()}}_controller.dart';
import 'presentation/{{name.snakeCase()}}_page.dart';

final {{name.camelCase()}}Module = OrbitalModule(
  path: '/{{name.snakeCase()}}',
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<{{name.pascalCase()}}Controller>(
          (i) => {{name.pascalCase()}}Controller(
            useCase: i.get<{{name.pascalCase()}}UseCase>(),
          ),
        ),
        OrbitalBinding.lazySingleton<{{name.pascalCase()}}UseCase>(
          (i) => {{name.pascalCase()}}UseCase(
            repository: i.get<{{name.pascalCase()}}Repository>(),
          ),
        ),
        OrbitalBinding.lazySingleton<{{name.pascalCase()}}Repository>(
          (i) => {{name.pascalCase()}}RepositoryImpl(
            restClient: i.get<RestClient>(),
          ),
        ),
      ],
      builder: {{name.camelCase()}}Build,
    ),
  ],
);
