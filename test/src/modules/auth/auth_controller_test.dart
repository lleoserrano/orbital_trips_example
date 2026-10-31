import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/data/repositories/auth_repository_impl.dart';
import 'package:orbital_trips_example/src/modules/auth/domain/usecases/auth_usecase.dart';
import 'package:orbital_trips_example/src/modules/auth/presentation/controller/auth_controller.dart';

import '../../../helpers/test_router.dart';

void main() {
  late AuthSessionController session;
  late AuthController controller;

  setUp(() {
    session = AuthSessionController();
    controller = AuthController(
      useCase: AuthUseCase(
        repository: AuthRepositoryImpl(
          authSession: session,
          restClient: FlakyRestClient(),
        ),
      ),
    )..onInit();
  });

  test('starts idle', () {
    expect(controller.state, isA<AuthInitial>());
  });

  test('the demo passcode opens the session', () async {
    final future = controller.login(
      email: 'traveler@example.com',
      passcode: AuthRepositoryImpl.demoPasscode,
    );
    expect(controller.state, isA<AuthLoading>());
    await future;

    expect(controller.state, isA<AuthSuccess>());
    expect(session.isLoggedIn, isTrue);
  });

  test('any other passcode is rejected without a session', () async {
    await controller.login(email: 'traveler@example.com', passcode: '000000');

    expect(controller.state, isA<AuthError>());
    expect((controller.state as AuthError).message, contains('123456'));
    expect(session.isLoggedIn, isFalse);
  });
}
