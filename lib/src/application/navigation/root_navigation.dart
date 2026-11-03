import '../router/app_router.dart';

/// Host-level navigation used after the shell is torn down (sign-out).
typedef RootNavigator = Future<void> Function(String path);

Future<void> defaultRootNavigator(String path) =>
    AppRouter.tripsRouter.routerDelegate.pushNamedAndRemoveAll(path);
