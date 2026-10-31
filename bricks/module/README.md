# module

Generates an Orbital module in `lib/src/modules/` with:

- `{{name}}_module.dart` — routes and bindings
- presentation — page, controller, sealed state
- domain — entity, repository, usecase
- data — repository impl (RestClient)

## Usage

```sh
mason get
mason make module --name home
```

Then register the module in `AppRouter` (or as a branch of the shell in
`trips_shell_module.dart`):

```dart
modules: [
  homeModule,
],
```
