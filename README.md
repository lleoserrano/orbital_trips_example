# Orbital Trips

Orbital Trips is a small Flutter travel app built to show the [Orbital](https://pub.dev/packages/orbital) packages working together in a real navigation tree: modules, dependency injection scopes, routing, state and debugging tools.

Each feature is a normal app screen that also demonstrates specific Orbital APIs. This README tells you, for every feature, what it does, which APIs it uses, what that proves, where the code is, which tests check it and how to try it by hand.

All data is fictitious. There is no backend: every "request" is a two-second delay in [`rest_client.dart`](lib/src/application/rest/rest_client.dart), and everything lives in memory.

## Contents

- [Run the app](#run-the-app)
- [Find an Orbital API](#find-an-orbital-api)
- [Features](#features)
- [App-wide behaviour](#app-wide-behaviour)
- [Architecture](#architecture)
- [Tests and coverage](#tests-and-coverage)
- [Known limitations](#known-limitations)

## Run the app

### Requirements

- Flutter with Dart 3.12.2 or newer (dependencies, analysis and tests were checked on Flutter 3.50.3).
- An Android device or emulator, or an iOS 15+ device or simulator. The project has no web or desktop targets.

### Get the dependencies

> **Read this first.** The committed `pubspec.yaml` has a `dependency_overrides` block that points the Orbital packages to a private Git repository. Without access to it, `flutter pub get` fails.

The same packages are published on pub.dev, and the project resolves with them. In your local copy:

1. Open `pubspec.yaml` and delete the whole `dependency_overrides:` block.
2. Run `flutter pub get`. This also rewrites `pubspec.lock` to use the published packages.

### Start it

```sh
flutter run                              # Material app
flutter run -t lib/main_cupertino.dart   # same routes, Cupertino app
```

### Sign in

Use any email that contains `@` and the passcode `123456`. The session is kept in memory, so you sign in again after a restart.

### Open a deep link

The app registers the `orbitaltrips` scheme on Android and iOS. Links have three slashes, because the part after them is the route:

```sh
# Android
adb shell "am start -a android.intent.action.VIEW -d 'orbitaltrips:///bookings'"

# iOS simulator
xcrun simctl openurl booted "orbitaltrips:///bookings"
```

If you are signed out, a link to a protected route opens sign-in first and then continues to its destination. The "Try it" steps below write links as `orbitaltrips:///...`; open them with one of these commands.

## Find an Orbital API

| Area | API | See it in |
|---|---|---|
| Router | `OrbitalRouter.routingConfig`, `OrbitalRoutingConfig` | [Router setup](#router-setup) |
| Router | Swapping the routing config at runtime | [Lab: Routing config](#lab) |
| Router | `OrbitalModule`, `OrbitalPageRoute` | Every feature |
| Router | Nested `OrbitalModuleRoute` | [Settings](#settings) |
| Router | `OrbitalShellRoute`, `OrbitalShellContext`, `switchBranch` | [Trips shell](#trips-shell) |
| Router | `OrbitalMiddleware` (redirect, block) | [Auth guard](#auth-guard), [Explore](#explore), [Bookings](#bookings) |
| Router | `OrbitalAsyncMiddleware` | [Booking wizard](#booking-wizard), [Tickets](#tickets) |
| Router | `appliesTo`, `OrbitalReactivationPolicy` | [Premium](#premium) |
| Router | `pageFactory`, `asyncNavigationBuilder` | [Splash](#splash), [Booking wizard](#booking-wizard), [Tickets](#tickets) |
| Router | Path, query, fragment and typed arguments | [Explore](#explore), [Trips](#trips), [Booking wizard](#booking-wizard) |
| Router | Redirect loop, not-found and startup errors | [Lab](#lab), [Not found](#not-found), [Splash](#splash) |
| Injection | `singleton`, `lazySingleton`, `factory` | [Trips](#trips), [Bookings](#bookings) |
| Injection | `singletonAsync`, `lazySingletonAsync`, `factoryAsync` | [Splash](#splash), [Explore](#explore), [Booking wizard](#booking-wizard) |
| Injection | `OrbitalKey`, `scope.register` at runtime | [Trips](#trips) |
| Injection | `dependsOn` with `OrbitalDependencyRef` | [Bookings](#bookings) |
| Injection | `getOrNull` | [Profile](#profile) |
| Injection | `persistentScope`, `OrbitalRetentionPolicy` | [Trips](#trips), [Explore](#explore) |
| Injection | Binding `dispose`, module `onInit` and `onExit` | [Booking wizard](#booking-wizard) |
| Injection | Container exceptions | [Lab: DI errors](#lab) |
| State | `StateMixin`, `emit`, `watch` | [Auth](#auth), [Trips](#trips) |
| State | `listen` between controllers | [Bookings](#bookings) |
| State | `onReady`, `addDisposer` | [Tickets](#tickets) |
| Debugging | `OrbitalLogger`, `reconfigure` | [Privacy](#privacy), [Lab: Log console](#lab) |
| Debugging | `OrbitalDebugBridge`, `debugSnapshot` | [Logging and DevTools](#logging-and-devtools), [Lab](#lab) |

## Features

| Feature | Routes | Main idea shown |
|---|---|---|
| [Splash](#splash) | `/splash`, `/splash/startup-error` | A route that waits for an async dependency |
| [Onboarding](#onboarding) | `/onboarding` | The simplest module |
| [Auth](#auth) | `/auth` | Page-scoped dependencies and state |
| [Trips shell](#trips-shell) | `/app` | Four tabs with independent stacks |
| [Trips](#trips) | `/trips`, `/trips/new`, `/trips/:tripId`, `/trips/:tripId/days/:dayIndex` | Persistent scopes and keyed bindings |
| [Explore](#explore) | `/explore`, `/explore/about`, `/explore/offline-map`, `/explore/:destinationId` | URI data and a persistent module |
| [Bookings](#bookings) | `/bookings`, `/bookings/:bookingId`, `/bookings/:bookingId/ticket` | Cross-tab state and link validation |
| [Booking wizard](#booking-wizard) | `/booking/flight`, `/booking/review` | State shared by the steps of a flow |
| [Tickets](#tickets) | `/tickets/:ticketId` | Async token check on a deep link |
| [Premium](#premium) | `/premium/lounges`, `/premium/lounges/:loungeId`, `/premium/upsell` | A guard that runs again on return |
| [Profile](#profile) | `/profile` | Optional dependency and sign-out |
| [Settings](#settings) | `/profile/settings`, `/profile/settings/notification-preferences`, `/profile/settings/privacy` | Nested modules |
| [Lab](#lab) | `/lab` and its demo pages | Errors and diagnostics on demand |

### Splash

**What you see.** "Preparing your trips" while the app configuration loads, then a short branded screen, then onboarding. If the configuration fails, you get a startup error page with "Try again".

**Orbital APIs and what they prove**

- `OrbitalBinding.singletonAsync<AppConfig>` on the route: the page is built only after the configuration is ready.
- `asyncNavigationBuilder` on the route: a page can replace the app's default loading screen with its own.
- `OrbitalMiddleware` redirect: `?failStartup=1` sends the user to `/splash/startup-error`. The flag belongs to one router instance, so a second router is not affected.
- `pushReplacementNamed`: the splash leaves the stack when it finishes.

**Code.** [`splash_module.dart`](lib/src/modules/splash/splash_module.dart), [`splash_fail_startup_middleware.dart`](lib/src/modules/splash/splash_fail_startup_middleware.dart), [`splash_page.dart`](lib/src/modules/splash/presentation/splash_page.dart), [`app_config_repository_impl.dart`](lib/src/application/config/app_config_repository_impl.dart)

**Tests**

- [`splash_page_test.dart`](test/src/modules/splash/splash_page_test.dart): loading state, splash, then onboarding; and the path with onboarding switched off, which goes to the shell.
- [`f5_routes_test.dart`](test/src/application/router/f5_routes_test.dart): startup failure, retry, and separate failure flags for two routers.
- [`app_config_repository_impl_test.dart`](test/src/application/config/app_config_repository_impl_test.dart) and [`startup_error_view_test.dart`](test/src/application/widgets/startup_error_view_test.dart): the repository option and the retry button.

**Try it.** Start the app to see the normal path. For the failure, open Profile > Open Lab > Fail startup, then tap "Try again".

### Onboarding

**What you see.** One introduction page. "Get started" opens sign-in, and Back returns to the introduction.

**Orbital APIs and what they prove**

- `OrbitalModule` with a single `OrbitalPageRoute` and no bindings: the minimum a module needs.
- `context.pushNamed('/auth')`: a push across modules keeps the previous page on the stack.

**Code.** [`onboarding_module.dart`](lib/src/modules/onboarding/onboarding_module.dart), [`onboarding_page.dart`](lib/src/modules/onboarding/presentation/onboarding_page.dart)

**Tests.** [`onboarding_page_test.dart`](test/src/modules/onboarding/onboarding_page_test.dart) taps "Get started" and goes back. [`r11_context_navigation_test.dart`](test/src/application/router/r11_context_navigation_test.dart) checks the stack after each navigation method.

**Try it.** After the splash, tap "Get started", then Back.

### Auth

**What you see.** An email and passcode form with field errors, a progress state and a wrong-passcode message. After sign-in you go to the page you first asked for, or to the Trips tab.

**Orbital APIs and what they prove**

- Bindings declared on the page route: the controller, use case and repository belong to this page's scope.
- `StateMixin<AuthState>` with `emit` and `controller.watch`: a sealed state drives the form.
- `routeContext` query parameters: `redirectTo` arrives through the URL.
- `pushNamedAndRemoveAll`: after sign-in, Back cannot return to the form.

**Code.** [`auth_module.dart`](lib/src/modules/auth/auth_module.dart), [`auth_page.dart`](lib/src/modules/auth/presentation/auth_page.dart), [`auth_controller.dart`](lib/src/modules/auth/presentation/controller/auth_controller.dart)

**Tests**

- [`auth_controller_test.dart`](test/src/modules/auth/auth_controller_test.dart): right and wrong passcodes.
- [`auth_page_test.dart`](test/src/modules/auth/auth_page_test.dart): empty fields, wrong passcode, and return to `redirectTo`.
- [`auth_redirect_after_login_test.dart`](test/auth_redirect_after_login_test.dart): a cold link to `/bookings` while signed out ends on the Bookings tab after sign-in.

**Try it.** Enter a wrong passcode, then `123456`. For the redirect, close the app, open `orbitaltrips:///bookings` and sign in.

### Trips shell

**What you see.** Four tabs with a floating navigation bar: Trips, Explore, Bookings and Profile. Each tab remembers its own pages. Tapping the active tab scrolls it to the top.

**Orbital APIs and what they prove**

- `OrbitalShellRoute` (experimental in Orbital) with four module branches: each tab keeps its own navigation stack.
- `eagerBranches: true`: opening `/app` creates all four branches before you visit them.
- `shell.switchBranch`, `shell.isBranchCreated`: tabs can be changed and inspected from code.
- `shell.switchError`: a blocked link inside a tab shows a banner and leaves the current tab in place.
- One `AuthGuardMiddleware` on the shell module protects every tab, and no branch is created while signed out.
- `shell.disposeBranches()`: sign-out disposes every tab's scope before the app goes to sign-in.
- `pageFactory` on the shell: all branches inherit the horizontal slide transition.

**Code.** [`trips_shell_module.dart`](lib/src/modules/trips/trips_shell_module.dart), [`trips_shell_page.dart`](lib/src/modules/trips/presentation/trips_shell_page.dart), [`trips_floating_nav_bar.dart`](lib/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart), [`shell_switch_error_banner.dart`](lib/src/modules/trips/presentation/widgets/shell_switch_error_banner.dart)

**Tests**

- [`trips_shell_features_test.dart`](test/src/modules/trips/trips_shell_features_test.dart): tabs, eager creation, independent stacks, scroll to top, and the blocked-link banner.
- [`trips_shell_navigation_test.dart`](test/src/modules/trips/trips_shell_navigation_test.dart): signed-out start, branch disposal on sign-out, and fresh branches on the next sign-in.
- [`trips_shell_middleware_order_test.dart`](test/src/modules/trips/trips_shell_middleware_order_test.dart): the shell guard runs before the branch middleware.
- [`trips_page_factory_test.dart`](test/src/application/widgets/trips_page_factory_test.dart): the transition used by the branches.

**Try it.** Open a trip, change tabs and come back: the trip is still open. Go to the Trips tab and open `orbitaltrips:///bookings/OB-UNBOOKED-0000` to see the banner.

### Trips

**What you see.** A list of trips with refresh. A trip shows its budget in euros and yen, a "Follow flight" button, "Book this trip", "View bookings for this trip" and one row per day. A day lists its activities. "New trip" is only a placeholder page.

**Orbital APIs and what they prove**

- `lazySingleton` repository: created on the first read, not when the module opens.
- `emit(..., force: true)`: refresh always delivers its result to the page. The same tap also skips the repository cache.
- Static and dynamic paths: `/trips/new` wins over `/trips/:tripId`.
- `persistentScope` with `persistentScopeKeyBuilder`: reopening a trip reuses its controller, and each trip has its own scope.
- `OrbitalRetentionPolicy(maxPageScopes: 3)`: the fourth trip you open releases the oldest retained one.
- `OrbitalKey('EUR')` and `OrbitalKey('JPY')`: two bindings of the same type live side by side.
- `scope.register` at runtime: "Follow flight" adds a binding to the open page. A second tap triggers `OrbitalDuplicateBindingException`, which the button handles.
- Hierarchical lookup: the day page reads a binding declared by the Trips module.
- Scope lifetime: a page scope stays usable during the exit animation. The day page's scope is disposed when the animation ends.
- `OrbitalShellContext.of(context).switchBranch`: a page inside a tab can move to another tab.

**Code.** [`trips_module.dart`](lib/src/modules/trips/trips_module.dart), [`trips_page.dart`](lib/src/modules/trips/presentation/trips_page.dart), [`trip_detail_page.dart`](lib/src/modules/trips/presentation/trip_detail_page.dart), [`itinerary_day_page.dart`](lib/src/modules/trips/presentation/itinerary_day_page.dart), [`new_trip_page.dart`](lib/src/modules/trips/presentation/new_trip_page.dart), [`follow_flight_button.dart`](lib/src/modules/trips/presentation/widgets/follow_flight_button.dart)

**Tests**

- List: [`trips_page_test.dart`](test/src/modules/trips/trips_page_test.dart), [`trips_page_scope_harness_test.dart`](test/src/modules/trips/trips_page_scope_harness_test.dart) and [`trips_list_controller_s01_s02_test.dart`](test/src/modules/trips/trips_list_controller_s01_s02_test.dart) cover loading, error, retry and refresh.
- Repository: [`trips_repository_c02_test.dart`](test/src/modules/trips/trips_repository_c02_test.dart) covers lazy creation and the cache.
- Routes and scopes: [`trips_routes_r07_r34_r35_r37_r50_test.dart`](test/src/modules/trips/trips_routes_r07_r34_r35_r37_r50_test.dart) covers path priority, the limit of three scopes, reuse, exit animations and system back.
- Detail: [`trip_detail_c01_c15_r47_s03_test.dart`](test/src/modules/trips/trip_detail_c01_c15_r47_s03_test.dart), [`trip_detail_controller_c01_test.dart`](test/src/modules/trips/trip_detail_controller_c01_test.dart), [`trip_detail_error_test.dart`](test/src/modules/trips/trip_detail_error_test.dart), [`trip_currency_formatter_c08_test.dart`](test/src/modules/trips/trip_currency_formatter_c08_test.dart) and [`follow_flight_c13_test.dart`](test/src/modules/trips/follow_flight_c13_test.dart).
- Day: [`itinerary_day_i02_test.dart`](test/src/modules/trips/itinerary_day_i02_test.dart).
- Booking hand-off: [`trip_detail_x08_escalated_args_test.dart`](test/src/modules/trips/trip_detail_x08_escalated_args_test.dart) checks that the trip summary reaches the wizard.

**Try it.** Open "Vexley → Spires" and tap "Follow flight Orbitair 1234" twice. Open "Day 3", then tap "Explore" to change tabs. To see retained scopes, open and close four trips, then look at Profile > Open Lab > Router state.

### Explore

**What you see.** A list of destinations, a sample weather line that appears when its service is ready, an About page and an "Offline map" button that is always refused with a "No connection" message.

**Orbital APIs and what they prove**

- `queryParametersAll`: `?tag=beach&tag=food` arrives as a list.
- Path parameter and fragment: `/explore/dest-qxn#map` gives the page both the id and the anchor.
- `persistentScope: true` on the module: the tags survive after you leave Explore, even outside the shell.
- `lazySingletonAsync<WeatherService>` with `isReady` and `getAsync`: the page shows a warm-up line and does not wait for the service. Leaving early causes no uncaught error.
- `createScope: false`: the About page opens without a scope of its own.
- `OrbitalMiddlewareResult.block`: the offline map is refused, a toast appears and a `trip_sync_failure` event is logged.

**Code.** [`explore_module.dart`](lib/src/modules/explore/explore_module.dart), [`explore_offline_map_middleware.dart`](lib/src/modules/explore/explore_offline_map_middleware.dart), [`explore_page.dart`](lib/src/modules/explore/presentation/explore_page.dart), [`explore_filters.dart`](lib/src/modules/explore/presentation/controller/explore_filters.dart), [`weather_service.dart`](lib/src/modules/explore/domain/services/weather_service.dart)

**Tests**

- [`explore_page_test.dart`](test/src/modules/explore/explore_page_test.dart): loading, About, error and retry.
- [`explore_r03_r08_r33_test.dart`](test/src/modules/explore/explore_r03_r08_r33_test.dart): tags, fragment, page without a scope, and the persistent module.
- [`explore_weather_c12_test.dart`](test/src/modules/explore/explore_weather_c12_test.dart) and [`explore_i05_debug_snapshot_test.dart`](test/src/modules/explore/explore_i05_debug_snapshot_test.dart): weather service before and after it is ready.
- [`explore_weather_real_app_test.dart`](test/explore_weather_real_app_test.dart) and [`explore_weather_disposed_test.dart`](test/explore_weather_disposed_test.dart): the same service in the full app, and disposal while it is pending.
- [`f5_routes_test.dart`](test/src/application/router/f5_routes_test.dart): the refused offline map.

**Try it.** Open Explore and watch the weather line change. Tap "Offline map". Open `orbitaltrips:///explore?tag=beach&tag=food` to see "Filters: beach, food"; go to another tab and back.

### Bookings

**What you see.** Sample tickets, plus "Linked trip: ..." when you arrive from a trip. A booking has a receipt page with "Share" and "Open ticket", and a short ticket page.

**Orbital APIs and what they prove**

- `dependsOn: [OrbitalDependencyRef.of<AuthSessionController>()]`: the container prepares the session before it creates the repository, whatever the order of the bindings.
- Synchronous `OrbitalMiddleware` with `block`: a link to an unknown booking never opens an empty page.
- `listen(..., fireImmediately: true)`: the Bookings controller follows the trip selected in another tab.
- `factory<ShareDraft>` with `OrbitalKey('booking-share')`: "Share" reads a keyed factory binding.
- `orbitalRouterDelegate.pushUri`: "Open ticket" goes to a full URI outside the tabs.
- Back from a deep link: when you are signed in, system back climbs from the ticket to the booking and then to the list. It does not leave the app.

**Code.** [`bookings_module.dart`](lib/src/modules/bookings/bookings_module.dart), [`bookings_ticket_middleware.dart`](lib/src/modules/bookings/bookings_ticket_middleware.dart), [`bookings_page.dart`](lib/src/modules/bookings/presentation/bookings_page.dart), [`booking_issued_page.dart`](lib/src/modules/bookings/presentation/booking_issued_page.dart), [`ticket_page.dart`](lib/src/modules/bookings/presentation/ticket_page.dart), [`shell_peer_controllers.dart`](lib/src/application/shell/shell_peer_controllers.dart)

**Tests**

- [`bookings_page_test.dart`](test/src/modules/bookings/bookings_page_test.dart): loading, error and retry.
- [`bookings_module_bindings_test.dart`](test/src/modules/bookings/bookings_module_bindings_test.dart): creation order, and the failure when the session binding is missing.
- [`bookings_listen_s04_test.dart`](test/src/modules/bookings/bookings_listen_s04_test.dart): the linked trip title.
- [`relogin_sign_out_linked_trip_test.dart`](test/relogin_sign_out_linked_trip_test.dart) and [`relogin_session_timeout_linked_trip_test.dart`](test/relogin_session_timeout_linked_trip_test.dart): the link between tabs still works after signing in again.
- [`shell_peer_controllers_test.dart`](test/src/application/shell/shell_peer_controllers_test.dart): resetting the connection between the Trips and Bookings controllers.
- [`share_draft_c03_test.dart`](test/src/modules/bookings/share_draft_c03_test.dart): the share factory.
- [`booking_coverage_widget_test.dart`](test/src/modules/booking/booking_coverage_widget_test.dart): Share and Back on the receipt.
- [`x01_x02_orbital_060_behaviors_test.dart`](test/src/application/router/x01_x02_orbital_060_behaviors_test.dart): system back from a deep-linked ticket.
- [`x02a_warm_ticket_after_bookings_link_test.dart`](test/src/application/router/x02a_warm_ticket_after_bookings_link_test.dart): a ticket link opens the ticket when Bookings was already reached through a link.

**Try it.** Open a trip and tap "View bookings for this trip". Then, still signed in, open `orbitaltrips:///bookings/OB-QXX-QXN-0312/ticket` and use system back twice.

### Booking wizard

**What you see.** Two steps: enter a traveler name, then review and finish. Finishing opens a receipt. Cancelling returns to the tabs.

**Orbital APIs and what they prove**

- Typed `arguments`: the trip page passes a `TripSummary` object with the navigation.
- Module-scoped `BookingWizardController`: the name is kept between steps, and a new visit starts with a new controller.
- Module `onInit` and `onExit`: hooks run when the flow is entered and left.
- `OrbitalAsyncMiddleware`: the price lock finishes before the review page opens. `?lock=blocked` redirects to the first step.
- Keyed `factoryAsync<QuoteRequest>`: each read creates a new quote.
- Binding `dispose`: the quote cache closes with the module scope, and closes only once.
- `pageFactory`, `asyncNavigationBuilder` and `asyncNavigationPageFactory`: page-level settings win over module-level ones.
- `popUntil` returns to the first step. `pushUriAndRemoveAll` clears the flow on finish and cancel.
- `isDisposed`: a request that finishes after the page is gone does not emit state.

**Code.** [`booking_module.dart`](lib/src/modules/booking/booking_module.dart), [`price_lock_middleware.dart`](lib/src/modules/booking/price_lock_middleware.dart), [`booking_flight_page.dart`](lib/src/modules/booking/presentation/booking_flight_page.dart), [`booking_review_page.dart`](lib/src/modules/booking/presentation/booking_review_page.dart), [`booking_wizard_controller.dart`](lib/src/modules/booking/presentation/controller/booking_wizard_controller.dart), [`offline_quote_cache.dart`](lib/src/modules/booking/domain/entities/offline_quote_cache.dart)

**Tests**

- [`booking_routes_test.dart`](test/src/modules/booking/booking_routes_test.dart): the main one. Arguments, hooks, price lock, page overrides, finish, cancel and state kept between steps.
- [`booking_presentation_wrappers_test.dart`](test/src/modules/booking/booking_presentation_wrappers_test.dart): module and page loading builders.
- [`quote_request_c06_test.dart`](test/src/modules/booking/quote_request_c06_test.dart): a new quote on each read, and the error without a trip summary.
- [`offline_quote_cache_test.dart`](test/src/modules/booking/offline_quote_cache_test.dart) and [`offline_quote_cache_i04_test.dart`](test/src/modules/booking/offline_quote_cache_i04_test.dart): closing once, and waiting for it during teardown.
- [`booking_wizard_controller_s05_test.dart`](test/src/modules/booking/booking_wizard_controller_s05_test.dart), [`booking_wizard_controller_coverage_test.dart`](test/src/modules/booking/booking_wizard_controller_coverage_test.dart) and [`booking_wizard_finish_error_test.dart`](test/src/modules/booking/booking_wizard_finish_error_test.dart): late results, retry and errors.
- [`booking_wizard_ui_blocker_test.dart`](test/src/modules/booking/booking_wizard_ui_blocker_test.dart) and [`booking_wizard_ui_blocker_error_test.dart`](test/src/modules/booking/booking_wizard_ui_blocker_error_test.dart): touches are blocked while finishing, and released after an error.
- [`booking_repository_sequence_q23_test.dart`](test/src/modules/booking/booking_repository_sequence_q23_test.dart): booking numbers.
- [`booking_coverage_widget_test.dart`](test/src/modules/booking/booking_coverage_widget_test.dart): the error screen, retry and cancel.

**Try it.** Open a trip, tap "Book this trip", type a name and tap "Continue to review". Tap "Back to flight step": the name is still there. Continue again and tap "Finish booking".

### Tickets

**What you see.** A boarding pass with a sample QR payload, opened from a link with a token. A valid token shows "Verifying boarding pass…" and then the pass. A wrong one shows "Invalid or expired ticket" and the pass does not open.

**Orbital APIs and what they prove**

- `OrbitalAsyncMiddleware` with `onBeforeRun` and `onAfterRun`: messages can be shown around an async check.
- Middleware order: the auth guard runs before the token check.
- `lazySingletonAsync<TicketCrypto>`: the slow service starts only after the token is accepted.
- `onReady`, a 30-second timer and `addDisposer`: the timer stops when the page is disposed.
- Route-level `pageFactory` and `asyncNavigationPageFactory`: the loading and final pages share one slide-up transition.
- Log redaction: the token does not appear in Orbital's log events, in scope names or in the text of a blocked navigation.
- Navigation from outside the shell: "Open booking ..." opens the booking inside the Bookings tab.

**Code.** [`tickets_module.dart`](lib/src/modules/tickets/tickets_module.dart), [`ticket_token_middleware.dart`](lib/src/modules/tickets/ticket_token_middleware.dart), [`ticket_page_factory.dart`](lib/src/modules/tickets/ticket_page_factory.dart), [`ticket_boarding_page.dart`](lib/src/modules/tickets/presentation/ticket_boarding_page.dart), [`ticket_controller.dart`](lib/src/modules/tickets/presentation/controller/ticket_controller.dart), [`ticket_vault.dart`](lib/src/modules/tickets/domain/services/ticket_vault.dart)

**Tests**

- Token check: [`ticket_token_middleware_r16_test.dart`](test/src/modules/tickets/ticket_token_middleware_r16_test.dart), [`ticket_token_middleware_r19_test.dart`](test/src/modules/tickets/ticket_token_middleware_r19_test.dart), [`ticket_vault_test.dart`](test/src/modules/tickets/ticket_vault_test.dart).
- Links and tabs: [`ticket_deep_link_r38_test.dart`](test/src/modules/tickets/ticket_deep_link_r38_test.dart), [`ticket_branch_deep_link_r49_test.dart`](test/src/modules/tickets/ticket_branch_deep_link_r49_test.dart), [`ticket_flow5_real_app_test.dart`](test/ticket_flow5_real_app_test.dart).
- Redaction: [`ticket_log_redaction_r39_c23_test.dart`](test/src/modules/tickets/ticket_log_redaction_r39_c23_test.dart), [`ticket_token_x06_redaction_test.dart`](test/src/modules/tickets/ticket_token_x06_redaction_test.dart).
- Service, timer and transition: [`ticket_crypto_c05_test.dart`](test/src/modules/tickets/ticket_crypto_c05_test.dart), [`ticket_controller_c10_c11_test.dart`](test/src/modules/tickets/ticket_controller_c10_c11_test.dart), [`ticket_page_factory_r24_test.dart`](test/src/modules/tickets/ticket_page_factory_r24_test.dart), [`app_ticket_unmount_test.dart`](test/app_ticket_unmount_test.dart).

**Try it.** Sign in, then open `orbitaltrips:///tickets/OB-PASS-QXX-QXN-0312?token=s3cr3t-qr` (a public sample token). Change the token to see the refusal.

### Premium

**What you see.** Two sample airport lounges for members. Non-members land on a page with "Join Orbital+ (sample)".

**Orbital APIs and what they prove**

- Two middlewares on one module: sign-in first, membership second.
- `appliesTo`: the guard skips `/premium/upsell`, so its own redirect does not loop.
- `OrbitalReactivationPolicy(rerunModuleMiddlewaresOnReactivate: true)`: the guard runs again when you go back to a page. An expired membership is caught at that moment.
- Root `MembershipController`: one state shared by the guard, these pages and the Lab.

**Code.** [`premium_module.dart`](lib/src/modules/premium/premium_module.dart), [`premium_guard_middleware.dart`](lib/src/modules/premium/premium_guard_middleware.dart), [`premium_pages.dart`](lib/src/modules/premium/presentation/premium_pages.dart), [`membership_controller.dart`](lib/src/modules/premium/presentation/controller/membership_controller.dart)

**Tests.** [`premium_guard_r18_r36_test.dart`](test/src/modules/premium/premium_guard_r18_r36_test.dart) covers redirects and the check on return. [`premium_pages_test.dart`](test/src/modules/premium/premium_pages_test.dart) covers joining and opening a lounge.

**Try it.** Go to Profile > Orbital+ lounges, tap "Join Orbital+ (sample)" and open a lounge. For the expiry, join first, open Profile > Open Lab, and tap "Let membership expire (sample)". The next visit to the lounges goes to the join page.

### Profile

**What you see.** A sample traveler, the number of tabs created, a premium perks line, and links to Settings, the Lab (debug builds), Orbital+ lounges and "Sign out".

**Orbital APIs and what they prove**

- `OrbitalShellContext.maybeOf` and `isBranchCreated`: a page can read the state of the shell around it.
- `getOrNull<PremiumPerks>`: a missing optional binding returns null and does not throw.
- `disposeBranches()` before navigation: sign-out clears the tabs and then opens sign-in.

**Code.** [`profile_module.dart`](lib/src/modules/profile/profile_module.dart), [`profile_page.dart`](lib/src/modules/profile/presentation/profile_page.dart), [`premium_perks.dart`](lib/src/modules/profile/domain/entities/premium_perks.dart)

**Tests**

- [`profile_page_test.dart`](test/src/modules/profile/profile_page_test.dart): loading, content, sign-out, error and retry.
- [`profile_premium_c12_test.dart`](test/src/modules/profile/profile_premium_c12_test.dart) and [`premium_perks_c12_test.dart`](test/src/modules/profile/domain/entities/premium_perks_c12_test.dart): with and without the optional binding.
- [`profile_sign_out_ui_blocker_test.dart`](test/src/modules/profile/profile_sign_out_ui_blocker_test.dart): touches are blocked during sign-out.

**Try it.** Sign in normally and open Profile: it says "Tabs created: 4 of 4". Tap "Sign out".

### Settings

**What you see.** A list with two pages: Notifications and Privacy & logging.

**Orbital APIs and what they prove**

- `OrbitalModuleRoute`: modules can be nested, giving `/profile/settings/privacy` from three modules.
- Inherited `pageFactory`: the settings module chooses a Cupertino transition, and its child modules use it too.

**Code.** [`settings_module.dart`](lib/src/modules/settings/settings_module.dart), [`settings_page.dart`](lib/src/modules/settings/presentation/settings_page.dart), [`settings_page_factory.dart`](lib/src/application/widgets/settings_page_factory.dart)

**Tests.** [`settings_cupertino_r27_test.dart`](test/src/modules/settings/settings_cupertino_r27_test.dart) checks the inherited transition. [`settings_coverage_f5_test.dart`](test/src/modules/settings/settings_coverage_f5_test.dart) and [`coverage_fill_f5_test.dart`](test/src/application/widgets/coverage_fill_f5_test.dart) open the pages and go back.

**Try it.** Open Profile > Settings.

#### Notification preferences

**What you see.** Two switches: "Trip reminders" (on) and "Explore highlights" (off). They change only the state in memory; no notification is sent.

**What it proves.** A nested module can own its repository, use case and controller, and `emit` updates the switches through `watch`.

**Code.** [`notification_preferences_module.dart`](lib/src/modules/settings/notification_preferences/notification_preferences_module.dart), [`notification_preferences_page.dart`](lib/src/modules/settings/notification_preferences/presentation/notification_preferences_page.dart)

**Tests.** [`settings_coverage_f5_test.dart`](test/src/modules/settings/settings_coverage_f5_test.dart) toggles the switches. [`coverage_fill_f5_test.dart`](test/src/application/widgets/coverage_fill_f5_test.dart) checks the load error.

**Try it.** Open Profile > Settings > Notifications and toggle both.

#### Privacy

**What you see.** Log presets (minimal, normal, verbose) and four log categories: route lifecycle, module lifecycle, middleware lifecycle and failures.

**What it proves.** `OrbitalLogger.reconfigure` changes what the running app logs, without a restart. With "Failures" off, failure events are filtered out.

**Code.** [`privacy_module.dart`](lib/src/modules/settings/privacy/privacy_module.dart), [`privacy_page.dart`](lib/src/modules/settings/privacy/presentation/privacy_page.dart), [`privacy_repository_impl.dart`](lib/src/modules/settings/privacy/data/repositories/privacy_repository_impl.dart)

**Tests**

- [`privacy_repository_c19_test.dart`](test/src/modules/settings/privacy/privacy_repository_c19_test.dart): saving reconfigures the logger.
- [`privacy_page_c19_test.dart`](test/src/modules/settings/privacy/privacy_page_c19_test.dart) and [`privacy_log_settings_c20_test.dart`](test/src/modules/settings/privacy/privacy_log_settings_c20_test.dart): presets and categories.
- [`trip_sync_failure_c24_test.dart`](test/src/application/logging/trip_sync_failure_c24_test.dart): an event is logged or filtered by category.

**Try it.** Open Profile > Settings > Privacy & logging, choose a preset and watch the debug console while you navigate.

### Lab

The Lab triggers errors and shows diagnostics that a normal app hides. It is registered only in debug builds and needs sign-in. Open it from Profile > Open Lab.

| Page | Route | What to do | What it proves |
|---|---|---|---|
| Index | `/lab` | Tap "Fail startup" or "Let membership expire (sample)" | App flows can be forced into rare states |
| DI errors | `/lab/di-errors` | Tap each button | Each container mistake has its own outcome (see below) |
| Router state | `/lab/router-state` | Tap "Push and pop probe" | `debugSnapshotListenable` reports the stack, retained scopes and pages still animating out; query values are hidden |
| Redirect loop | `/lab/redirect-loop` | Tap "Simulate loop" | `maxRedirects` stops the loop and an error toast appears |
| Routing config | `/lab/routing-config` | Tap "Swap config" | A new config applies outside the shell; it is refused and logged while the shell is mounted |
| Log console | `/lab/log-console` | Add the adapter, or use the legacy writer, then navigate | Log events can be read with `addEventListener`, an adapter or a writer, and are released on exit |
| Debug snapshot | `/lab/snapshot` | Tap "Acquire handle", then "Dispose handle" | `OrbitalDebugBridge.enable` returns a handle that controls the bridge |
| Mini-router | `/lab/mini-router` | Tap "Open raw loading" | A second `OrbitalRouter` can run inside a page, and shows Orbital's default loading screen |
| Nested shell | `/lab/nested-shell` | Tap "Mount nested shell" | A shell inside a shell is not supported, and the error says so |

The router state page also uses `/lab/router-state/probe`, and the redirect loop uses `/lab/redirect-loop/a` and `/lab/redirect-loop/b`. `/lab-swapped` exists only after a successful swap.

The DI errors page covers:

| Button | Result |
|---|---|
| Get before ready | `OrbitalNotReadyException` |
| Cyclic graph | `OrbitalDependencyCycleException` |
| Missing binding | `OrbitalMissingDependencyException` |
| Disposed scope | `OrbitalScopeDisposedException` |
| Slow dispose | Teardown stops waiting after `disposeTimeout` |
| Invalid routes | `OrbitalDuplicateRouteException` |
| Module id collision | `OrbitalModuleIdCollisionException` |
| Factory with lifecycle | `ArgumentError` |

"Swap config" works only when the tabs are not mounted. To see it succeed, start the app from `orbitaltrips:///lab/routing-config`, sign in, tap "Swap config" and then "Open swapped route".

**Code.** [`lab_module.dart`](lib/src/modules/lab/lab_module.dart), [`lab_demos.dart`](lib/src/modules/lab/domain/lab_demos.dart), [`lab_page.dart`](lib/src/modules/lab/presentation/lab_page.dart), [`lab_demo_pages.dart`](lib/src/modules/lab/presentation/lab_demo_pages.dart), [`lab_mini_router_page.dart`](lib/src/modules/lab/presentation/lab_mini_router_page.dart)

**Tests**

- [`lab_demos_test.dart`](test/src/modules/lab/lab_demos_test.dart): the result of each DI demo.
- [`lab_pages_test.dart`](test/src/modules/lab/lab_pages_test.dart): every page in the first table.
- [`lab_page_test.dart`](test/src/modules/lab/lab_page_test.dart): sign-in guard and "Fail startup".
- [`app_router_lab_registration_test.dart`](test/src/application/router/app_router_lab_registration_test.dart): the Lab is absent when it is switched off.
- [`lab_snapshot_test.dart`](integration_test/lab_snapshot_test.dart): the debug snapshot and the mini-router on a device.

## App-wide behaviour

### Router setup

**What it does.** One router serves both the Material and the Cupertino app. It holds all modules, the root bindings, the default transition and the default loading screen.

**What it proves**

- `OrbitalRouter.routingConfig` takes its modules from a `ValueNotifier<OrbitalRoutingConfig>` and works as a standard Flutter `RouterConfig`.
- Defaults set on the config (`pageFactory`, `asyncNavigationBuilder`) apply unless a module or page sets its own.
- An incoming platform link becomes the initial route. Without one, the app starts at `/splash`.
- Root bindings are visible to every module.

**Code.** [`app_router.dart`](lib/src/application/router/app_router.dart), [`app_bindings.dart`](lib/src/application/bindings/app_bindings.dart), [`trips_page_factory.dart`](lib/src/application/widgets/trips_page_factory.dart), [`global_async_loading_surface.dart`](lib/src/application/widgets/global_async_loading_surface.dart)

**Tests.** In `test/src/application/router`: [`app_router_test.dart`](test/src/application/router/app_router_test.dart) (initial route), [`r01_router_config_test.dart`](test/src/application/router/r01_router_config_test.dart) (standard `RouterConfig`), [`r02_production_modules_test.dart`](test/src/application/router/r02_production_modules_test.dart) (modules), [`app_router_retention_async_test.dart`](test/src/application/router/app_router_retention_async_test.dart) (retention and loading), [`r26_production_page_factory_test.dart`](test/src/application/router/r26_production_page_factory_test.dart) (transition), [`r14_context_scope_access_test.dart`](test/src/application/router/r14_context_scope_access_test.dart) (reading scopes from `context`) [`max_redirects_loop_test.dart`](test/src/application/router/max_redirects_loop_test.dart) (redirect limit) and [`global_async_loading_surface_test.dart`](test/src/application/widgets/global_async_loading_surface_test.dart) (default loading screen).

**Try it.** Open any two deep links from this page.

### Material and Cupertino hosts

**What it does.** [`lib/main.dart`](lib/main.dart) starts `MaterialApp.router` ([`app.dart`](lib/src/app.dart)) and [`lib/main_cupertino.dart`](lib/main_cupertino.dart) starts `CupertinoApp.router` ([`app_cupertino.dart`](lib/src/app_cupertino.dart)).

**What it proves.** The route tree does not depend on the host widget.

**Tests.** [`main_cupertino_r28_test.dart`](test/main_cupertino_r28_test.dart) starts the Cupertino app. [`widget_test.dart`](test/widget_test.dart) goes through the Material app from splash to sign-out.

**Try it.** Run both commands from [Start it](#start-it).

### Auth guard

**What it does.** Sends signed-out users to `/auth?redirectTo=<destination>`. It protects the tabs, the booking wizard, tickets, premium and the Lab.

**What it proves.** One middleware on a module protects all its routes. For a link to a tab, `redirectTo` is `/app`, and Orbital opens the requested tab page after sign-in.

**Code.** [`auth_guard_middleware.dart`](lib/src/application/auth/auth_guard_middleware.dart), [`auth_session_controller.dart`](lib/src/application/auth/auth_session_controller.dart)

**Tests.** [`auth_guard_middleware_test.dart`](test/src/application/auth/auth_guard_middleware_test.dart), [`trips_shell_middleware_order_test.dart`](test/src/modules/trips/trips_shell_middleware_order_test.dart) and [`auth_redirect_after_login_test.dart`](test/auth_redirect_after_login_test.dart).

**Try it.** Sign out and open `orbitaltrips:///premium/lounges`.

### Session timeout

**What it does.** Signs the user out after 2 minutes without touches, or after 30 seconds in the background.

**What it proves.** App code outside the widget tree can dispose the shell's branches and navigate through the router.

**Code.** [`session_timeout_controller.dart`](lib/src/application/session/session_timeout_controller.dart), [`app_session_timeout_handler.dart`](lib/src/application/session/app_session_timeout_handler.dart), [`root_navigation.dart`](lib/src/application/navigation/root_navigation.dart)

**Tests.** [`session_timeout_controller_test.dart`](test/src/application/session/session_timeout_controller_test.dart), [`session_timeout_logout_test.dart`](test/session_timeout_logout_test.dart), [`session_background_timeout_test.dart`](test/session_background_timeout_test.dart), [`session_timeout_ui_blocker_test.dart`](test/session_timeout_ui_blocker_test.dart), [`app_dispose_test.dart`](test/app_dispose_test.dart) and [`root_navigation_test.dart`](test/src/application/navigation/root_navigation_test.dart).

**Try it.** Sign in, leave the app in the background for more than 30 seconds and come back.

### UI blocker

**What it does.** Blocks touches and back navigation during critical work: finishing a booking and signing out.

**What it proves.** The router accepts a custom `backButtonDispatcher`, so the app can refuse system back.

**Code.** [`ui_blocker_controller.dart`](lib/src/application/ui/ui_blocker_controller.dart), [`ui_blocker_overlay.dart`](lib/src/application/ui/ui_blocker_overlay.dart), [`ui_blocker_pop_guard.dart`](lib/src/application/ui/ui_blocker_pop_guard.dart), [`ui_blocker_back_button_dispatcher.dart`](lib/src/application/ui/ui_blocker_back_button_dispatcher.dart)

**Tests.** [`ui_blocker_controller_test.dart`](test/src/application/ui/ui_blocker_controller_test.dart), [`ui_blocker_overlay_test.dart`](test/src/application/ui/ui_blocker_overlay_test.dart), [`ui_blocker_pop_guard_state_test.dart`](test/src/application/ui/ui_blocker_pop_guard_state_test.dart), [`app_ui_blocker_system_back_test.dart`](test/src/application/ui/app_ui_blocker_system_back_test.dart), [`app_router_ui_blocker_back_dispatcher_q19_test.dart`](test/src/application/router/app_router_ui_blocker_back_dispatcher_q19_test.dart) and [`orbital_trips_app_ui_blocker_q09_test.dart`](test/orbital_trips_app_ui_blocker_q09_test.dart).

**Try it.** Tap "Finish booking" in the wizard and press back at once.

### Toasts

**What it does.** Shows up to three short messages over any page. Tap one to dismiss it.

**What it proves.** The router's `onNavigationError` callback and the middlewares can report problems without a page of their own.

**Code.** [`trips_toast_controller.dart`](lib/src/application/toast/trips_toast_controller.dart), [`trips_toast_host.dart`](lib/src/application/toast/trips_toast_host.dart)

**Tests.** [`trips_toast_controller_test.dart`](test/src/application/toast/trips_toast_controller_test.dart) and [`trips_toast_host_test.dart`](test/src/application/toast/trips_toast_host_test.dart).

**Try it.** Tap "Offline map" in Explore.

### App exit and system back

**What it does.** System back at the root asks "Exit Orbital Trips?". On inner pages it goes back one page.

**What it proves.** `onPopRoute` handles back at the root, and `canHandlePopRoute` tells Android in advance whether the app will handle it.

**Code.** [`app_exit_coordinator.dart`](lib/src/application/navigation/app_exit_coordinator.dart)

**Tests.** [`app_exit_r32_test.dart`](test/src/application/navigation/app_exit_r32_test.dart), [`coverage_gaps_f5_test.dart`](test/src/application/widgets/coverage_gaps_f5_test.dart), [`x01_x02_orbital_060_behaviors_test.dart`](test/src/application/router/x01_x02_orbital_060_behaviors_test.dart) and [`android_manifest_back_test.dart`](test/android/android_manifest_back_test.dart).

**Try it.** On Android, press back on the Trips list.

### Not found

**What it does.** An unknown route shows "Lost in transit" with "Go back".

**What it proves.** `notFoundPageBuilder` places the page above the current stack, so the tab you were on keeps its state.

**Code.** [`not_found_view.dart`](lib/src/application/widgets/not_found_view.dart)

**Tests.** [`not_found_stack_test.dart`](test/src/application/router/not_found_stack_test.dart), [`not_found_view_test.dart`](test/src/application/widgets/not_found_view_test.dart) and [`f5_routes_test.dart`](test/src/application/router/f5_routes_test.dart).

**Try it.** Open `orbitaltrips:///nowhere`, then tap "Go back".

### Logging and DevTools

**What it does.** Sends Orbital events to the debug console, keeps an audit list of scope events in memory, and connects the app to Orbital's DevTools extension under the name "Orbital Trips".

**What it proves**

- `OrbitalLogger` accepts custom categories, colours and adapters.
- A custom `OrbitalScopeFactory` can observe every scope that is created and disposed, and limit teardown to 3 seconds.
- `enableOrbitalDevtools` can start before the router, with a limit of 500 events.

**Code.** [`app_logging.dart`](lib/src/application/logging/app_logging.dart), [`auditing_scope_factory.dart`](lib/src/application/logging/auditing_scope_factory.dart), [`auditing_log_store.dart`](lib/src/application/logging/auditing_log_store.dart), [`orbital_devtools_bootstrap.dart`](lib/src/application/logging/orbital_devtools_bootstrap.dart)

**Tests.** [`trips_logger_test.dart`](test/src/application/logging/trips_logger_test.dart), [`auditing_scope_factory_test.dart`](test/src/application/logging/auditing_scope_factory_test.dart), [`auditing_log_store_test.dart`](test/src/application/logging/auditing_log_store_test.dart), [`default_orbital_scope_factory_test.dart`](test/src/application/logging/default_orbital_scope_factory_test.dart), [`orbital_devtools_integration_test.dart`](test/src/application/logging/orbital_devtools_integration_test.dart), [`b02_enable_orbital_devtools_test.dart`](test/src/application/logging/b02_enable_orbital_devtools_test.dart) and [`c28_debug_registry_test.dart`](test/src/application/logging/c28_debug_registry_test.dart).

**Try it.** Run in debug mode, open Flutter DevTools and choose the Orbital tab.

### Theme, text size and error views

**What it does.** Provides light and dark themes, limits text scaling to 1.1, and replaces Flutter's red error screen with a friendly one. This part is plain Flutter, not Orbital.

**Code.** [`app_theme.dart`](lib/src/application/theme/app_theme.dart), [`app_text_scale_shell.dart`](lib/src/application/widgets/app_text_scale_shell.dart), [`friendly_error_view.dart`](lib/src/application/widgets/friendly_error_view.dart), [`error_retry_view.dart`](lib/src/application/widgets/error_retry_view.dart)

**Tests.** [`app_theme_test.dart`](test/src/application/theme/app_theme_test.dart), [`small_screen_large_text_test.dart`](test/src/application/theme/small_screen_large_text_test.dart), [`app_text_scale_shell_test.dart`](test/src/application/widgets/app_text_scale_shell_test.dart), [`friendly_error_view_test.dart`](test/src/application/widgets/friendly_error_view_test.dart), [`error_retry_view_test.dart`](test/src/application/widgets/error_retry_view_test.dart), [`skeleton_overflow_landscape_test.dart`](test/src/application/widgets/skeletons/skeleton_overflow_landscape_test.dart) and [`f5_screen_overflow_landscape_test.dart`](test/src/application/widgets/f5_screen_overflow_landscape_test.dart).

**Try it.** Switch the device to dark mode or increase its text size.

## Architecture

```text
lib/
  main.dart, main_cupertino.dart   entry points
  src/
    app.dart, app_cupertino.dart   host widgets
    application/                   shared by the whole app: router, bindings,
                                   session, logging, theme, shared widgets
    modules/<feature>/
      <feature>_module.dart        routes, bindings, middlewares
      data/                        repository implementations
      domain/                      entities, repository contracts, use cases
      presentation/                pages, controllers, sealed states
```

- Features without data, such as onboarding, have only a module file and pages.
- Dependencies point inwards: page > controller > use case > repository contract. The module file connects the contract to its implementation.
- A binding lives in the smallest scope that needs it: page, module, shell or root.

This is how the route tree is built:

```mermaid
flowchart TD
  R[OrbitalRouter] --> S[splash]
  R --> O[onboarding]
  R --> A[auth]
  R --> H[shell /app]
  R --> B[booking]
  R --> K[tickets]
  R --> P[premium]
  R --> L[lab, debug only]
  H --> T[trips]
  H --> E[explore]
  H --> BK[bookings]
  H --> PR[profile]
  PR --> ST[settings]
  ST --> N[notification preferences]
  ST --> PV[privacy]
```

### Create a module

The repository includes a [Mason](https://pub.dev/packages/mason_cli) template with this structure:

```sh
dart pub global activate mason_cli
mason get
mason make module --name my_feature
```

Then add the new module to [`app_router.dart`](lib/src/application/router/app_router.dart), or to the shell branches in [`trips_shell_module.dart`](lib/src/modules/trips/trips_shell_module.dart). See [`bricks/module/README.md`](bricks/module/README.md).

## Tests and coverage

Get the dependencies first, as described in [Get the dependencies](#get-the-dependencies).

```sh
flutter test                         # unit and widget tests
flutter test test/src/modules/trips  # one feature
bash tool/coverage.sh                # all tests, requires 100% line coverage of lib/
bash tool/format.sh                  # formatting check
flutter analyze --no-fatal-infos     # static analysis
flutter test integration_test        # needs a device or simulator
```

- Tests mirror `lib/src` under `test/src`. Tests that start the whole app are directly in `test/`.
- Some test file names contain short codes. They are internal labels and you can ignore them.
- [`fictitious_fixtures_test.dart`](test/src/application/data/fictitious_fixtures_test.dart) checks that the sample data is consistent.
- Set `COVERAGE_MIN=90` before the coverage command to accept a lower limit.
- On Flutter 3.50.3, `flutter analyze` reports deprecation infos about the Material and Cupertino imports, and no errors or warnings. Without `--no-fatal-infos` they make the command fail.
- [`app_flows_test.dart`](integration_test/app_flows_test.dart) checks the unknown-route page, the exit question, the debug bridge and the Cupertino app on a device.

[`docs/coverage-matrix.md`](docs/coverage-matrix.md) and [`manual-script.md`](manual-script.md) are the maintainers' working notes. You do not need them to use this example.

## Known limitations

**Setup**

- The committed dependency overrides need access to a private repository. See [Get the dependencies](#get-the-dependencies).

**Sample behaviour**

- Nothing is saved. A restart clears the session, membership, settings and any booking you made, although the exit message says trips stay saved.
- "New trip" has no form.
- A finished booking opens its receipt but is not added to the Bookings list. Its number starts again each time you open the wizard.
- An unknown trip id shows the first sample trip, not an error.
- `/booking/flight` needs the trip sent by "Book this trip". Opened from a link, it keeps waiting.
- Explore tags are shown but do not filter the list.
- Joining Orbital+ does not change the "Premium perks" line in Profile, because no module registers that optional binding.
- "Visits" on a trip always shows 1.
- If you open a booking ticket link while signed out, system back after sign-in goes to the Trips tab, not to the booking.
- If you open a boarding pass link with a wrong token while signed out, the sign-in form stays open after you sign in.
- The blocked-link banner stays visible when another link opens a different tab. Dismiss it or tap a tab.
- In the Cupertino app, a session timeout opens sign-in without the "Signed out" message.

**Orbital behaviour to know about**

- `OrbitalShellRoute` is marked experimental.
- A link straight to a tab creates only that tab. `eagerBranches` creates all four when you open `/app`.
- A shell inside another shell is not supported.
- The routing config cannot be swapped while the shell is mounted.
- Query values are redacted in logs, but `debugSnapshot().currentUri` keeps the full URI. Do not print it if your links carry secrets.
