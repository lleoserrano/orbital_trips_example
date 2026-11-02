import 'package:orbital/orbital.dart';

import '../../application/auth/auth_session_controller.dart';
import '../../application/rest/rest_client.dart';
import '../../application/shell/shell_peer_controllers.dart';
import 'bookings_ticket_middleware.dart';
import 'data/repositories/bookings_repository_impl.dart';
import 'domain/entities/share_draft.dart';
import 'domain/repositories/bookings_repository.dart';
import 'domain/usecases/bookings_usecase.dart';
import 'presentation/booking_issued_page.dart';
import 'presentation/bookings_page.dart';
import 'presentation/controller/bookings_controller.dart';
import 'presentation/ticket_page.dart';

/// Bookings branch. Exercises:
/// 1. `dependsOn`: [BookingsRepository] declares readiness on the root
///    [AuthSessionController] (bookings belong to the signed-in traveler):
///    the container makes the session ready before it creates the
///    repository, even though the factory never reads it. Both bindings are
///    eager `singleton`s at module level, so the scope creates them while
///    it initializes, prerequisites first: the use case is declared first
///    but is created after the repository it reads.
/// 2. [BookingsTicketMiddleware], a synchronous middleware on every route of
///    the module, which runs after the shell's auth guard.
/// 3. A ticket detail route pushed inside the branch, so the Bookings tab
///    keeps its own stack while the traveler switches tabs.
final bookingsModule = OrbitalModule(
  path: '/bookings',
  middlewares: const [BookingsTicketMiddleware()],
  bindings: [
    OrbitalBinding.singleton<BookingsUseCase>(
      (i) => BookingsUseCase(repository: i.get<BookingsRepository>()),
    ),
    OrbitalBinding.singleton<BookingsRepository>(
      (i) => BookingsRepositoryImpl(restClient: i.get<RestClient>()),
      dependsOn: [OrbitalDependencyRef.of<AuthSessionController>()],
    ),
    OrbitalBinding.factory<ShareDraft>(
      (i) => ShareDraft(
        bookingId: 'OB-QXN-QXM-1104',
        message: 'Orbitair booking share draft',
      ),
      key: const OrbitalKey('booking-share'),
    ),
  ],
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<BookingsController>((i) {
          final controller = BookingsController(
            useCase: i.get<BookingsUseCase>(),
          );
          i.get<ShellPeerControllers>().registerBookings(controller);
          return controller;
        }),
      ],
      builder: bookingsBuild,
    ),
    OrbitalPageRoute(path: '/:bookingId/ticket', builder: ticketBuild),
    OrbitalPageRoute(path: '/:bookingId', builder: bookingIssuedBuild),
  ],
);
