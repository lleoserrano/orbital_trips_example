part of '{{name.snakeCase()}}_controller.dart';

sealed class {{name.pascalCase()}}State {
  const {{name.pascalCase()}}State();
}

final class {{name.pascalCase()}}Initial extends {{name.pascalCase()}}State {
  const {{name.pascalCase()}}Initial();
}

final class {{name.pascalCase()}}Loading extends {{name.pascalCase()}}State {
  const {{name.pascalCase()}}Loading();
}

final class {{name.pascalCase()}}Success extends {{name.pascalCase()}}State {
  const {{name.pascalCase()}}Success(this.data);

  final {{name.pascalCase()}} data;
}

final class {{name.pascalCase()}}Error extends {{name.pascalCase()}}State {
  const {{name.pascalCase()}}Error(this.message);

  final String message;
}
