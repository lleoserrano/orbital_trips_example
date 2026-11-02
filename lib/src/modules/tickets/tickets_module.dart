import 'package:orbital/orbital.dart';

import '../../application/auth/auth_guard_middleware.dart';
import '../../application/rest/rest_client.dart';
import 'domain/entities/ticket_request_context.dart';
import 'domain/services/ticket_crypto.dart';
import 'domain/services/ticket_vault.dart';
import 'presentation/controller/ticket_controller.dart';
import 'presentation/ticket_boarding_page.dart';
import 'ticket_page_factory.dart';
import 'ticket_token_middleware.dart';

/// Host-level boarding pass with token gate and async crypto (Flow 5).
final ticketsModule = OrbitalModule(
  path: '/tickets',
  middlewares: const [AuthGuardMiddleware(), TicketTokenMiddleware()],
  bindings: [
    OrbitalBinding.singleton<TicketRequestContext>(
      (_) => TicketRequestContext(),
    ),
    OrbitalBinding.singleton<TicketVault>((_) => const TicketVaultImpl()),
    OrbitalBinding.lazySingletonAsync<TicketCrypto>((i) async {
      final crypto = TicketCrypto(i.get<RestClient>());
      await crypto.warmUp();
      return crypto;
    }),
  ],
  routes: [
    OrbitalPageRoute(
      path: '/:ticketId',
      pageFactory: ticketSlideUpPageFactory,
      asyncNavigationPageFactory: ticketSlideUpAsyncPageFactory,
      asyncNavigationBuilder: ticketSlideUpAsyncNavigationBuilder,
      bindings: [
        OrbitalBinding.singleton<TicketController>(
          (i) => TicketController(
            ticketId: i.get<TicketRequestContext>().activeTicketId ?? '',
            cryptoFuture: i.getAsync<TicketCrypto>(),
          ),
        ),
      ],
      builder: ticketBoardingBuild,
    ),
  ],
);
