import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import 'controller/{{name.snakeCase()}}_controller.dart';

Widget {{name.camelCase()}}Build(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return const _{{name.pascalCase()}}Page();
}

class _{{name.pascalCase()}}Page extends StatefulWidget {
  const _{{name.pascalCase()}}Page();

  @override
  State<_{{name.pascalCase()}}Page> createState() =>
      _{{name.pascalCase()}}PageState();
}

class _{{name.pascalCase()}}PageState extends State<_{{name.pascalCase()}}Page> {
  @override
  Widget build(BuildContext context) {
    final controller = context.getOrbital<{{name.pascalCase()}}Controller>();

    return Scaffold(
      appBar: AppBar(title: const Text('{{name.titleCase()}}')),
      body: controller.watch(
        (state) => switch (state) {
          {{name.pascalCase()}}Loading() ||
          {{name.pascalCase()}}Initial() =>
            const Center(child: CircularProgressIndicator()),
          {{name.pascalCase()}}Success(:final data) =>
            Center(child: Text(data.name)),
          {{name.pascalCase()}}Error(:final message) =>
            Center(child: Text('Error: $message')),
        },
      ),
    );
  }
}
