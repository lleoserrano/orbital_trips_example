# orbital_trips_example

A fictitious travel app used as an end-to-end test bed for the
[`orbital`](https://pub.dev/packages/orbital) packages (state management + routing +
dependency injection, together with `orbital_state`, `orbital_core`, `orbital_router` and
`orbital_injector`). Each feature exists to exercise a specific Orbital capability in a
realistic app — not just to look like a complete travel app. All people, places and
bookings in the app are sample data.

Phase **F0** built the scaffold and the shell; phase **F1** (ORB-16) adds the splash with
async `AppConfig`, the shell features (eager branches, per-branch stacks, `switchError`
banner, shell sign-out), Bookings `dependsOn` + a sync middleware, and the session
timeout. Phase **F2** (ORB-17) adds the trips list and itinerary stack (persistent trip
scopes, keyed currency formatters, runtime flight follow), explore filters and deep links,
profile `getOrNull` perks, bookings listening to the selected trip, loading skeletons, and
the route/retention behaviours listed in the table below. Phase **F3** (ORB-18) adds the
`/booking` wizard (module scope, `onInit`/`onExit`, keyed async quote, price-lock
middleware, UI blocker on finish, issued booking receipt with Share/Open ticket). Phase
**F4** (ORB-19) adds `orbitaltrips:///` ticket deep links with token verification and log
redaction, plus the `/premium` area with its guard and reactivation policy.

## How to run

```bash
fvm flutter pub get
fvm flutter run                  # pick a device
fvm flutter run -d iphone        # iOS simulator (iOS 15.0+)
fvm flutter run -d emulator-5554 # Android emulator

# Static analysis (must report no issues)
fvm flutter analyze
bash tool/format.sh   # lib + test only; see note on `dart format .` below

# Full test suite with the coverage gate (see "Coverage")
bash tool/coverage.sh
```

Sign-in is fictitious: **any email + passcode `123456`**. The session lives in memory
only, so every cold start begins signed out. After **2 minutes without a touch** (or 30s
in the background) the session expires and the app returns to sign-in.

## Dependencies (Orbital 0.6.0)

`pubspec.yaml` declares `orbital*: ^0.6.0`. Until those versions are on pub.dev, the six
packages resolve through **`dependency_overrides`** pinned to
[`flutter_getit`](https://github.com/academiadoflutter/flutter_getit) commit `febe6f8`
(branch `lleoserrano/orb-5-fixes`). The repo is private — you need GitHub access to
`academiadoflutter/flutter_getit`. `pubspec.lock` is committed (git URLs only, no local
paths).

## Navigation map

```
/splash (async AppConfig) ─┬─ onboarding on → /onboarding → /auth (sign-in, ?redirectTo=…)
                           └─ onboarding off → /app ─(guard)→ /auth?redirectTo=/app
/auth ──sign-in──► /app (shell, auth-guarded, eager branches)
                     ├─ branch trips    (/trips)
                     ├─ branch explore  (/explore)
                     ├─ branch bookings (/bookings, /bookings/:bookingId, /bookings/:bookingId/ticket — sync middleware)
                     └─ branch profile  (/profile — "Tabs created", Sign out)
/booking (auth-guarded overlay) ─ /booking/flight (TripSummary args) → /booking/review (async QuoteRequest, PriceLockMiddleware)
/tickets/:ticketId?token=… (auth-guarded, async TicketTokenMiddleware, slide-up) ─ "Open booking" → bookings branch
/premium (auth + PremiumGuard, reactivation) ─ /premium/lounges → /premium/lounges/:loungeId; non-members → /premium/upsell
```

Flows:

1. **Return to destination (Flow 1).** Signed out, any guarded URI goes to
   `/auth?redirectTo=…`; sign-in returns there. Host routes (e.g. `/lab`) come back
   through `redirectTo`; tab deep links (e.g. `/bookings/OB-QXN-QXM-1104`) come back
   through Orbital's pending shell navigation (see "Deviations").
2. **Shell sign-out (Flow 2).** Profile → Sign out closes the session, calls
   `disposeBranches()` and lands on `/auth` with no branch scope left. The session
   timeout runs the same teardown and shows "Signed out after a period of inactivity."

Top-level routes (outside the shell): `/lab` (debug builds, from Profile). Any other URI
renders the router's not-found page ("Lost in transit").

## What each feature does and which Orbital capability it exercises

| Feature | Routes | What it does | Orbital capability | How to validate / where in the code |
|---|---|---|---|---|
| **Splash** | `/splash` | Loading view while `AppConfig` resolves (2s fake request), then the brand for 1.2s, then onboarding (or the shell when `onboardingEnabled` is off) | `OrbitalBinding.singletonAsync<AppConfig>` on the splash route + route-level `asyncNavigationBuilder` (async navigation), `pushReplacementNamed` | Cold start. Test: `test/src/modules/splash/splash_page_test.dart` |
| **Onboarding** | `/onboarding` | Welcome page with the sample route line; "Get started" opens sign-in | `OrbitalPageRoute`, `context.pushNamed` | After the splash. Code: `lib/src/modules/onboarding/` |
| **Sign-in** | `/auth` | Email + passcode form, fake 2s request, inline validation | Full module layers, `StateMixin` sealed state, `queryParams['redirectTo']`, `pushNamedAndRemoveAll` | Wrong passcode shows an error. Tests: `test/src/modules/auth/` |
| **Auth gate** | `/app` | Signed-out navigation into the shell redirects to `/auth?redirectTo=…`, then back | `AuthGuardMiddleware` (`OrbitalMiddlewareResult.redirect`) once at the shell module | Deep link `/bookings` while signed out. Test: `test/auth_redirect_after_login_test.dart` |
| **Shell (4 tabs)** | `/app` → `/trips`, `/explore`, `/bookings`, `/profile` | Floating pill nav bar (`TripsFloatingNavBar`); independent stack per tab; all tabs load at sign-in; Profile shows "Tabs created: 4 of 4" | `OrbitalShellRoute(eagerBranches: true)` + `OrbitalShellBranchStack`, `isBranchCreated`, `OrbitalShellContext`, `BottomNavigationReselect` scroll-to-top on reselect, tab `pageFactory` inherited by branches | Switch tabs; re-tap a tab to scroll to top. Test: `test/src/modules/trips/trips_shell_features_test.dart` |
| **Switch error banner** | any tab | A branch link that a middleware blocks (e.g. `/bookings/OB-UNBOOKED-0000`) keeps the current tab and shows a dismissible banner | `OrbitalShellState.switchError` (`OrbitalNavigationBlockedException`) | Test: `test/src/modules/trips/trips_shell_features_test.dart` |
| **Bookings + tickets** | `/bookings`, `/bookings/:ticketId` | Ticket list; a ticket opens inside the Bookings tab; unknown ticket ids are blocked | Module-level eager `singleton`s with `dependsOn` (`BookingsRepository` → `AuthSessionController`), sync `BookingsTicketMiddleware` after the shell guard | Tests: `test/src/modules/bookings/bookings_module_bindings_test.dart`, `test/src/modules/trips/trips_shell_middleware_order_test.dart` |
| **Trips list (F2)** | `/trips`, `/trips/new` | Sorted fictitious trips, skeleton while loading, toolbar refresh, FAB to new trip | `TripsListController` + `StateMixin` (S01/S02/S03), `TripsRepository` `lazySingleton` (C02), `SkeletonTripList` | Tests: `test/src/modules/trips/trips_page_test.dart`, `trips_list_controller_s01_s02_test.dart`, `trips_repository_c02_test.dart`, `skeleton_overflow_landscape_test.dart` |
| **Trip detail (F2)** | `/trips/:tripId` | Eager `TripDetailController`, keyed EUR/JPY budgets, follow flight, view bookings, day tiles | Persistent page scope `trip:<id>` (C01), keyed `TripCurrencyFormatter` (C08), runtime `FlightWatcher` (C13/C15), `OrbitalShellContext` (R47), `maxPageScopes: 3` (R35) | Tests: `trip_detail_c01_c15_r47_s03_test.dart`, `trip_detail_controller_c01_test.dart`, `follow_flight_c13_test.dart`, `trips_routes_r07_r34_r35_r37_r50_test.dart` (`R35 opening four trips…`, `R35 persistent trip scope…`, `R35 persistent scope keys…`, `R37 mid-exit pop…`, `F2 day stack survives explore tab switch`, R50) |
| **Itinerary day (F2)** | `/trips/:tripId/days/:dayIndex` | Day activities + Explore shortcut | Hierarchical module lookup `TripsUseCaseMarker` (`domain/entities/trips_usecase_marker.dart`, bound in the trips module scope) (I02), child route under trips module (R34) | Tests: `itinerary_day_i02_test.dart` |
| **Explore filters (F2)** | `/explore`, `/explore/:id`, `/explore/about` | Tag filters from query (kept when leaving Explore and coming back), map fragment, persistent module scope | `persistentScope` on explore module holding `ExploreUseCase` and `ExploreFilters` (R33), query + fragment (R08), scope-less about (R03), `WeatherService` + `isReady` (C12) | Tests: `explore_r03_r08_r33_test.dart`, `explore_weather_c12_test.dart` |
| **Profile perks (F2)** | `/profile` | Premium line via optional binding | `getOrNull<PremiumPerks>()` (C12) | Tests: `profile_premium_c12_test.dart`, `premium_perks_c12_test.dart` |
| **Bookings ↔ trips (F2)** | Bookings tab | Linked trip title follows selection | `BookingsController.listen(..., fireImmediately: true)` (S04) | Test: `bookings_listen_s04_test.dart` |
| **Booking wizard (F3)** | `/booking`, `/booking/flight`, `/booking/review`, `/bookings/:bookingId` | Trip detail **Book this trip** → flight step (traveler name) → review (price lock) → issued receipt; Cancel/Finish via delegate URIs; Share uses keyed `ShareDraft` factory | Module scope `module:/booking` with `onInit`/`onExit`; keyed `factoryAsync<QuoteRequest>` (C06); `OfflineQuoteCache` + `dispose:` → `close()` (C07/I04); `PriceLockMiddleware` (R20); presentation precedence page > module > app (R23); module-scoped `BookingWizardController` (S05); UI blocker on finish (R12 critical step) | Tests: `test/src/modules/booking/` (`booking_routes_test.dart`, `quote_request_c06_test.dart`, `offline_quote_cache_i04_test.dart`, `booking_wizard_controller_s05_test.dart`, `share_draft_c03_test.dart` in bookings/, `booking_wizard_ui_blocker_test.dart`, `test/src/application/ui/ui_blocker_*_test.dart`); overflow cases in `skeleton_overflow_landscape_test.dart` |
| **Ticket deep links (F4)** | `/tickets/:ticketId?token=…`, `orbitaltrips:///tickets/OB-PASS-QXX-QXN-0312?token=s3cr3t-qr` | Boarding pass with a QR payload refreshed every 30s, opened by deep link or **Open ticket**; an invalid token shows "Invalid or expired ticket" and keeps the previous page; **Open booking** goes to the bookings branch | `TicketTokenMiddleware` block + UI hooks (R16, R19); `lazySingletonAsync<TicketCrypto>` (C05); `onReady` + `addDisposer(timer.cancel)` (C10, C11); slide-up page and async page factories (R24); scheme parsing and manifests (R38); redaction (R39, C23); branch link (R49) | Tests: `test/src/modules/tickets/`, `test/ticket_flow5_real_app_test.dart` |
| **Premium area (F4)** | `/premium/lounges`, `/premium/lounges/:loungeId`, `/premium/upsell` | Profile **Orbital+ lounges**; non-members land on upsell; a membership that expires on a lounge detail redirects to upsell on Back | `PremiumGuard` `redirect` + `appliesTo` (R18); `rerunModuleMiddlewaresOnReactivate` (R36); root-bound `MembershipController` | Tests: `test/src/modules/premium/` |
| **Sign-out** | Profile tab | Closes the session, disposes the branches, returns to `/auth` | `OrbitalShellState.disposeBranches()` via `AppShellController` | Profile → Sign out. Tests: `test/src/modules/trips/trips_shell_navigation_test.dart`, `test/src/modules/profile/` |
| **Session timeout** | app-wide | 2 min idle or 30s backgrounded signs out, disposes the branches, lands on `/auth` with a snackbar; any touch restarts the countdown | `SessionTimeoutController` (root binding + global, `WidgetsBindingObserver`), `Listener` in `MaterialApp.builder` | Tests: `test/src/application/session/`, `test/session_timeout_logout_test.dart`, `test/session_background_timeout_test.dart` |
| **Not found** | any unknown URI | "Lost in transit" page with "Go back"; scrolls instead of overflowing on a landscape phone at large text | `notFoundPageBuilder` (not-found is a result, not an exception) | Navigate to an unknown path. Test: `test/src/application/widgets/not_found_view_test.dart` |
| **Lab (F6)** | `/lab`, `/lab/di-errors`, `/lab/router-state`, `/lab/redirect-loop`, `/lab/routing-config`, `/lab/log-console`, `/lab/snapshot`, `/lab/mini-router`, `/lab/nested-shell` | Debug-only demos: DI errors, invalid routes and module id collision, router state, redirect loop stopped at `maxRedirects: 4` with a toast, Swap config (refused with the shell mounted, applied outside it), log adapters and legacy writer, bridge handle and health issues, a bundle mini-router with the default loading surface, and the nested shell explanation. **Let membership expire (sample)** stays for Flow 6 | C16, C17, C21, C22, C25, C27, B01, R05, R10, R13, R21, R25, R40, R42, R51; `labModule` only when `includeLab` is true |

Phase **F5** (ORB-20) adds startup failure handling, offline explore errors, system back at the shell root, Profile **Settings** (Cupertino transitions), privacy logging controls, and a Cupertino entrypoint.

| Feature | Routes | What it does | Orbital capability | How to validate / where in the code |
|---|---|---|---|---|
| **Startup failure (F5)** | `/splash?failStartup=1`, `/splash/startup-error` | Lab **Fail startup** or query flag redirects to a retry page; success continues the normal splash flow | Module middleware + router-scoped `SplashStartupOptions` (`appBindings`) + `errorPageBuilder` / dedicated error route | Lab → Fail startup. Tests: `test/src/application/router/f5_routes_test.dart` (`R30 …`) |
| **Offline map (F5)** | `/explore/offline-map` | Blocked navigation shows a **No connection** toast and `logError('trip_sync_failure')` | `OrbitalMiddleware` block + `OrbitalLogger.logError` (C24) | Explore → Offline map. Test: `f5_routes_test.dart` (`R31 …`) |
| **System back (F5)** | shell root | Android back at the tab root opens **Exit Orbital Trips?**; Exit calls `SystemNavigator.pop` (injectable in tests) | `OrbitalRouter.onPopRoute` + shell `popRouteFromSystem` | Test: `test/src/application/navigation/app_exit_r32_test.dart` |
| **Settings (F5)** | `/profile/settings`, `/profile/settings/notification-preferences`, `/profile/settings/privacy` | Notifications toggles; Privacy log preset + category toggles via `reconfigure` / `copyWith` / `allows()` | [`settingsModule`](lib/src/modules/settings/settings_module.dart) nested via `OrbitalModuleRoute` under [`profileModule`](lib/src/modules/profile/profile_module.dart) + inherited `pageFactory` (`CupertinoPage`) (R04, R27) | Profile → Settings. Tests: `f5_routes_test.dart` (`R04`), `test/src/modules/settings/` (`settings_cupertino_r27_test.dart`, `privacy_*_test.dart`) |
| **Cupertino host (F5)** | `lib/main_cupertino.dart` | Same Orbital router tree under `CupertinoApp.router` | Material-agnostic router (R28) | `flutter run -t lib/main_cupertino.dart`. Test: `test/main_cupertino_r28_test.dart` |
| **Text scale cap (ORB-15)** | app-wide | Clamps accessibility text scaling to **1.1×**, matching orbital-bank `lib/src/app.dart:70` (`textScaler.clamp(maxScaleFactor: 1.1)`), in both Material and Cupertino entrypoints via [`AppTextScaleShell`](lib/src/application/widgets/app_text_scale_shell.dart) | `MediaQuery.textScaler.clamp` in `AppTextScaleShell` | Test: `test/src/application/widgets/app_text_scale_shell_test.dart` |

## How to read the code (architecture)

The app follows the reference app's single architecture: **layered Clean Architecture
(`domain`/`data`/`presentation`) + controller/state with `StateMixin`, built on
`orbital`**. Dependencies always flow one way:

```
page (presentation) → controller (presentation) → usecase (domain) → repository (interface, domain)
                                                                            ↑
                                          repository impl (data) — implements the interface
```

### Fictitious data

Sample trips, destinations, bookings and tickets live under
`lib/src/application/data/fixtures/`. Repository implementations read from
[`FictitiousFixtures`](lib/src/application/data/fixtures/fictitious_fixtures.dart) after
a fake latency hop through [`RestClient`](lib/src/application/rest/rest_client.dart) — no
network and no real people or companies.

### Canonical module tree

Modules with data (`auth`, `trips`, `explore`, `bookings`, `booking`, `profile`) follow this tree.
The four tab modules were generated with the `module` brick (see "Generating a module"):

```
lib/src/modules/<feature>/
├── <feature>_module.dart          # OrbitalModule: path, middlewares, bindings, routes
├── domain/
│   ├── entities/                  # immutable value objects
│   ├── repositories/<feature>_repository.dart    # abstract interface class
│   └── usecases/<feature>_usecase.dart
├── data/
│   └── repositories/<feature>_repository_impl.dart   # fixtures + RestClient latency
└── presentation/
    ├── <feature>_page.dart        # <feature>Build(...) + page; getOrbital + watch
    ├── controller/<feature>_controller.dart   # extends OrbitalLifecycle with StateMixin<XState>
    ├── controller/<feature>_state.dart        # part file, sealed states
    └── widgets/                   # module-specific widgets
```

### Simplified pattern (modules without data)

`splash`, `onboarding` and `lab` only have `presentation/` (page, no controller), like the
reference's `splash`. The shell lives next to the trips branch, mirroring the reference's
`home/home_shell_module.dart`: `trips/trips_shell_module.dart`,
`trips/presentation/trips_shell_page.dart` and
`trips/presentation/widgets/trips_floating_nav_bar.dart`.

### `application/` layer (app-wide infra)

Everything cross-cutting lives in `lib/src/application/`: `auth` (session, shell
controller, guard), `bindings`, `config` (`AppConfig` + repository), `data/fixtures`, `logging` (`tripsLogger`,
`AuditingScopeFactory`), `rest` (fake `RestClient`), `session` (`SessionTimeoutController`,
`SessionTimeoutState`), `router` (`AppRouter.tripsRouter` via
`.routingConfig`, `OrbitalRetentionPolicy(64/3)` for trip page scopes (R35), global
`GlobalAsyncLoadingSurface`), `theme` and `widgets` (tab page factory, not-found, friendly/error/loading views,
`BottomNavigationReselect`, `FriendlyErrorView`). Global infra singletons are top-level `final`s
(`authSessionController`, `appShellController`, `sessionTimeoutController`, `tripsLogger`,
`auditingLogStore`)
exposed to every module through `application/bindings/app_bindings.dart`.

[`main.dart`](lib/main.dart) sets `ErrorWidget.builder` to [`FriendlyErrorView`](lib/src/application/widgets/friendly_error_view.dart),
calls [`configureOrbitalDevtools`](lib/src/application/logging/orbital_devtools_bootstrap.dart)
(with `OrbitalDebugOptions(maxEventHistory: 500)` and `appId: 'Orbital Trips'`) **before**
`runApp`, so DevTools is ready before `AppRouter.tripsRouter` mounts. The production
router is built via `AppRouter.buildTripsRouter()` (DevTools bridge on by default,
`devtoolsAppId: 'Orbital Trips'`; `labModule` is registered only when
`includeLab` is true, defaulting to `kDebugMode`); isolated widget tests pass
`enableDevtoolsBridge: false` on their own `OrbitalRouter` instances, and pass
`includeLab: false` when they must prove `/lab` is absent.

### Rules carried over from the reference

1. Sealed states in a `part` file; pages `switch` over them inside `controller.watch`.
2. Pages are private (`_XPage`) unless a test needs the type; each module exposes `xBuild`.
3. Bindings: controller `singleton`, usecase and repository `lazySingleton`.
4. `setState` only for ephemeral UI state (form fields); business state goes through
   the controller.
5. Auth middlewares are app-level (`application/auth`), attached once per module.

## Generating a module

```bash
dart pub global activate mason_cli
mason get
mason make module --name <name>
```

The brick lives in `bricks/module` (mustache templates are excluded from analysis and
from `dart format lib test`). `mason get` rewrites `mason-lock.json` with an absolute
path; the committed lock and `.mason/bricks.json` use the relative path `bricks/module`,
so restore them before committing.

## Tests — where each behavior is proven

| Area | Files | What they prove |
|---|---|---|
| Full journey | `test/widget_test.dart` | `main()` → splash → onboarding → sign-in → 4 tabs → lab → sign-out |
| Protected deep link | `test/auth_redirect_after_login_test.dart` | Cold start on `/bookings` → `/auth?redirectTo=…` → back on Bookings |
| Splash (C04, R22) | `test/src/modules/splash/splash_page_test.dart` | Loading view while `AppConfig` resolves, then splash, then onboarding; onboarding off → guard → sign-in → Trips |
| Middlewares (R15, R17) | `test/src/modules/trips/trips_shell_middleware_order_test.dart` | Shell `AuthGuardMiddleware` runs before the sync `BookingsTicketMiddleware`, both continue; signed out, the guard redirects and returns to the deep-linked ticket |
| Shell (R43–R45, R48) | `test/src/modules/trips/trips_shell_features_test.dart` | 4 tabs, eager branches + "Tabs created", deep-link eager limitation, reselect, `switchError` banner, per-branch stacks; Back on a ticket opened from the list pops to the same list page (same page key and `State`, no refetch) |
| Shell sign-out (R46) | `test/src/modules/trips/trips_shell_navigation_test.dart` | Signed out, `/app` redirects to `/auth?redirectTo=/app` before the shell mounts (no branch scope, no fetch); sign-out disposes every `shell-branch:*` scope before navigating to `/auth`, and signing in mounts fresh branches |
| DI (C09, I03) | `test/src/modules/bookings/bookings_module_bindings_test.dart` | `dependsOn` creates and readies the lazy session before the repository is created; both bindings eager; register → wait → ready event order |
| Session timeout | `test/src/application/session/session_timeout_controller_test.dart`, `test/session_timeout_logout_test.dart` | Fake-time thresholds, activity reset, background resume, `applyState`/`resetState`; in the app, a touch resets; 2 min idle or 30s backgrounded (29s is not enough) disposes every branch before `/auth` is pushed, then a snackbar shows |
| Auth | `test/src/modules/auth/` | Controller states; validation, wrong passcode, keyboard submit, `redirectTo` |
| Tabs | `test/src/modules/{trips,explore,bookings,profile}/` | Labelled loader, placeholder, friendly error + retry, sign-out, lab entry |
| Infra | `test/src/application/` | Guard redirect, page factory transitions, not-found fallback, theme brand contract (WCAG AA), `tripsLogger`, `AuditingScopeFactory` (3s dispose timeout), DevTools via `configureOrbitalDevtools`, retention/async router wiring, redirect loop guard, `FriendlyErrorView`, `ErrorRetryView`, `GlobalAsyncLoadingSurface`, **`ui_blocker_controller_test.dart` / `ui_blocker_overlay_test.dart`** (F3) |
| Scope harness | `test/helpers/orbital_scope_harness.dart`, used by `test/src/modules/trips/trips_page_scope_harness_test.dart` | `OrbitalScopeProvider` wrapper for widget tests: the Trips page renders data from a fake `TripsRepository` injected through the harness scope, and a failing fake drives the error → "Try again" → success path |
| **F2 Orbital features** | `test/src/modules/trips/*_{c01,c02,c08,c13,i02,r07,r34,r35,r37,r50,s01,s02}_*.dart`, `trip_detail_c01_c15_r47_s03_test.dart`, `explore/explore_r03_r08_r33_test.dart`, `explore_weather_c12_test.dart`, `profile/profile_premium_c12_test.dart`, `bookings/bookings_listen_s04_test.dart`, `application/shell/shell_peer_controllers_test.dart`, `application/widgets/skeletons/skeleton_overflow_landscape_test.dart` | Each test name includes the feature id it proves (C01, R35, S03, …). |
| **F3 booking wizard** | `test/src/modules/booking/*.dart`, `test/src/modules/bookings/share_draft_c03_test.dart`, `test/src/application/ui/ui_blocker_controller_test.dart`, `test/src/application/ui/ui_blocker_overlay_test.dart` | C03, C06, C07, I04, R06, R09, R12, R20, R23, S05; UI blocker counter/taps/back; scope re-entry; overflow sweep for booking pages |
| **F4 tickets and premium** | `test/src/modules/tickets/*.dart`, `test/src/modules/premium/*.dart`, `test/ticket_flow5_real_app_test.dart`, `test/explore_weather_disposed_test.dart`, `test/app_dispose_test.dart` | C05, C10, C11, C23, R16, R18, R19, R24, R36, R38, R39, R49; overflow cases in `skeleton_overflow_landscape_test.dart`; no uncaught error when `module:/explore` is disposed with weather pending; the idle timer stops on unmount |

Shared helpers live in `test/helpers/` (`app_start.dart`, `log_in.dart`,
`orbital_event_log.dart`, `test_router.dart`, `orbital_scope_harness.dart`,
`shell_teardown_probe.dart`). `OrbitalEventLog` records a verbose logger's events so
tests can assert the order of middleware, scope and injector events.
`ShellTeardownProbe` does the same for the real app: it records which branch scopes
`auditingLogStore` saw disposed when `tripsLogger` reports the navigation to `/auth`. The real `OrbitalTripsApp` cancels the 2-minute idle timer when
it unmounts (`test/app_dispose_test.dart`), and the extra `sessionTimeoutController.dispose()`
some tests call in a `finally` is safe. Use `orbital_scope_harness.dart`
(`createTestOrbitalScope` + `pumpWithOrbitalScope`) to test a page in isolation
with fake dependencies, as `trips_page_scope_harness_test.dart` does.

## Formatting

`dart format .` fails in this repo (exit code 65) because Mustache templates under
`bricks/` are not Dart. Use `bash tool/format.sh` (runs `dart format --output=none
--set-exit-if-changed lib test`) or `dart format lib test` before commits — same
constraint as the reference bank app.

## Coverage

```bash
bash tool/coverage.sh                 # fails below 100% line coverage of lib/
COVERAGE_MIN=95 bash tool/coverage.sh # custom threshold
```

The script runs `flutter test --coverage`, fails if any test fails, sums `LF`/`LH` for
every `lib/` file in `coverage/lcov.info` with `awk` (no `lcov`/`genhtml` needed), lists
files below 100%, prints the total and exits non-zero below `COVERAGE_MIN` (default 100).

## Deviations from the reference app (F1)

The items below were reviewed and accepted as deviations for ORB-16.

- **Sign-in stays at `/auth` (`authModule`)**, matching the bank's module and route name.
  `/auth` accepts `?redirectTo` and returns there after sign-in. The bank does not
  validate `redirectTo`, so neither does this app (no allow-list). Covered by
  `test/src/modules/trips/trips_shell_middleware_order_test.dart` (R17) and
  `test/auth_redirect_after_login_test.dart`.
- **`AppConfig` is bound on the splash route, not in `appBindings`.** A root
  `singletonAsync` holds the router's bootstrap, and Orbital 0.6.0 renders the not-found
  page until the root scope is ready (pinned in
  `test/src/application/router/app_router_retention_async_test.dart`). A route-level
  `singletonAsync` goes through async navigation, so the splash can show its loading
  view. The bank's splash has no async config. Tracked as Orbital bug ORB-24
  (target 0.7.0).
- **Sign-in and the splash land on `/app`, not on a tab URI.** `eagerBranches` only
  applies when the shell mounts on its own path; a tab deep link mounts only that branch
  (pinned in `trips_shell_features_test.dart`).
- **Tab deep links come back through Orbital, not `redirectTo`.** The shell guard sees
  the shell URI, so `redirectTo=/app`; the router keeps the tab URI as a pending shell
  navigation and applies it after sign-in.
- **A deep-linked ticket is alone in the Bookings stack**, so its Back button replaces
  it with `/bookings`.
- **Onboarding lives at `/onboarding`** (the bank uses `/landing`).
- **Bookings uses module-level eager singletons with `dependsOn`** (the bank's
  `spacesModule` uses `lazySingleton` + `dependsOn`) so the ordered eager init is
  observable.
- **The Bookings sync middleware is `BookingsTicketMiddleware`**, named after what it
  guards: the ticket route.
- **Session timeout:** 2 minutes idle, 30 seconds in the background; a pointer-down
  resets the idle timer. On timeout the branches are disposed, the app goes to `/auth`
  and a snackbar shows through a `ScaffoldMessenger` key.
- **Profile and session-timeout sign-out use the UI blocker `try`/`finally`**, matching the bank: `ProfilePage._signOut` and `OrbitalTripsApp._handleSessionTimeout` wrap branch disposal and navigation in `uiBlocker.show()` / `uiBlocker.hide()`. Widget tests live in `test/src/modules/profile/profile_sign_out_ui_blocker_test.dart` and `test/session_timeout_ui_blocker_test.dart`.
- **The timeout snackbar is a plain `SnackBar`**, not error-styled. The bank uses
  `AppSnackBarType.error`; the trips app has no `AppSnackBar` yet.
- **The splash brand shows for 1.2s** (the bank's shows for 3s): shorter for the demo.

Not ported in F1:

- `LoanSessionTimeoutState`: it does not apply to the trips app (no loan feature).

**ORB-15 (ported in F5):** both entrypoints wrap the tree in [`AppTextScaleShell`](lib/src/application/widgets/app_text_scale_shell.dart) (`textScaler.clamp(maxScaleFactor: 1.1)`), matching orbital-bank `lib/src/app.dart:70`.

## Deviations from the reference app (F2)

- **Loading skeletons** live under `lib/src/application/widgets/skeletons/`, like the bank's. Only part of the bank's set is ported: `ShimmerBox`, `SkeletonTile`, `SkeletonCard` and `SkeletonProfile`. `SkeletonProfile` uses a scrollable, height-aware layout so landscape phones (~844×390) do not overflow (ORB-14); the bank’s fixed-height column overflowed by ~160px.
  - **Not ported:** the bank's `SkeletonTileList` and `SkeletonCardList`, and its banking skeletons (`skeleton_account_overview`, `skeleton_card`, `skeleton_insights`, `skeleton_loan`, `skeleton_quote_list`, `skeleton_split_bills`, `skeleton_transfer_form`). The trips app has no screen that would use them.
  - **Added:** `SkeletonAdaptiveTileList` (in `skeleton_list.dart`) replaces the bank's fixed-count `SkeletonTileList`. It fits as many tiles as the available height allows, so it does not overflow in landscape. Trips-specific skeletons are also added: `SkeletonTripList`, `SkeletonTripDetail`, `SkeletonItineraryDay` and `SkeletonExplore`.
- **Shimmer** uses the shared `ShimmerBox` helper; widget tests wrap apps in `MediaQuery(disableAnimations: true)` so `pumpAndSettle` does not hang on infinite shimmer animations.
- **Trip detail deep links in tests** use `initialUri: '/trips/:id'` and helpers in `test/helpers/test_router.dart` so tiles are on-stage (shell horizontal transitions otherwise push taps off-screen).
- **Itinerary day “Explore”** is covered end-to-end by `F2 day stack survives explore tab switch` in `test/src/modules/trips/trips_routes_r07_r34_r35_r37_r50_test.dart` (Day 3 › day-page Explore › Trips tab › still Day 3); the harness `OrbitalShellContext` fake in `itinerary_day_i02_test.dart` is kept for the unit-level branch-switch check.
- **Auditing scope factory parent identity:** the app’s `AuditingScopeFactory` wrapper (`lib/src/application/logging/auditing_scope_factory.dart`) used to expose the inner container as `parent`, which made Orbital dispose persistent `trip:<id>` page scopes instead of retaining them; child wrappers now point at their wrapper parent. Any custom `OrbitalScopeFactory` wrapper must preserve parent identity.
- **Explore weather** tests register `exploreModule` bindings and a `FlakyRestClient` so the sample weather line resolves without waiting on real network latency.
- **Retention policy** is `OrbitalRetentionPolicy(maxModuleScopes: 64, maxPageScopes: 3)`, so at most three persistent `trip:<id>` page scopes are kept (R35). The bank uses `maxModuleScopes: 64, maxPageScopes: 64` for the whole router. Explore keeps `persistentScope` on the module (R33).
- **Fictitious itineraries** (e.g. Vexley → Spires, flight `Orbitair 1234` from the fictitious airline "Orbitair") exist only in the trips app; the bank has no matching feature.
- **Module-level bindings instead of the brick's route-level ones.** The bank's `module` brick binds the controller, use case and repository on the module's `/` route. The trips module binds `TripsRepository`, `TripsUseCase`, `TripsUseCaseMarker`, the keyed formatters and `TripsListController` on the module. Pages other than `/` read them. The detail page reads `TripsListController` and the formatters, including when it is deep-linked with no `/` route below it. The day page reads `TripsUseCaseMarker` and `TripsUseCase`. The Bookings peer link reads `TripsListController`. Explore binds its repository, use case, `ExploreFilters` and `WeatherService` on the module, which holds them in its `persistentScope` (R33). Only the controllers stay route-level. Bookings' module-level eager singletons are listed under F1. Profile follows the brick.
- **Keyed currency formatters** (`TripCurrencyFormatter` plus `EurTripCurrencyFormatter` and `JpyTripCurrencyFormatter`) live in `trips/domain/services/trip_currency_formatter.dart`. They are bound under `OrbitalKey('EUR')` and `OrbitalKey('JPY')`. The bank's `currency_formatter.dart` is a presentation utility under `account_overview/presentation/utils/` and is not keyed.
- **`TripsUseCaseMarker`** lives in `trips/domain/entities/trips_usecase_marker.dart`. The bank has no equivalent marker; the marker only exists for the I02 hierarchical lookup.
- **`PremiumPerks` is intentionally never bound in production.** The bank has no `PremiumPerks`. The profile page reads it with `getOrNull<PremiumPerks>()`, so the running app always takes the absent path and hides the perk line. The bound path ("Orbit lounge") is only exercised by tests that register the binding (`profile_premium_c12_test.dart`).
- **Imports** follow the bank's style: relative imports inside `lib/`; in `test/`, `package:orbital_trips_example/...` for `lib/` and relative imports for `test/helpers/`. (The bank itself has three `package:` self-imports in `lib/`; the trips app has none.)

## Lab notes (F6)

- **`/lab/raw-loading` is `/raw-loading` inside the mini-router.** The app router has a global async builder, so the default loading surface only appears on a router without one.
- **Integration coverage of C25/C27 reads the debug controller in-process.** The `ext.orbital.debug.snapshot` service extension itself was checked by hand over the VM service.

## Deviations from the reference app (F3)

- **`UiBlockerController` + `UiBlockerOverlay`** live under `lib/src/application/ui/` (English docs), mounted in `lib/src/app.dart` above the router stack, stack-counted like the bank. The booking wizard **Finish booking** path and both sign-out paths (Profile and session timeout) wrap critical work in `show`/`hide`. Unlike the bank, **system back is blocked inside the navigator/router**: [`UiBlockerPopGuard`](lib/src/application/ui/ui_blocker_pop_guard.dart) wraps routed pages (via page factories) with `PopScope(canPop: false)` while blocked, and [`UiBlockerBackButtonDispatcher`](lib/src/application/ui/ui_blocker_back_button_dispatcher.dart) is passed into [`AppRouter.buildTripsRouter`](lib/src/application/router/app_router.dart) so Android system back is consumed at the root. The overlay only [`AbsorbPointer`](lib/src/application/ui/ui_blocker_overlay.dart)s taps — it sits in `MaterialApp.builder` as a sibling of the navigator, so a `PopScope` on the overlay would not intercept in-app `Navigator.maybePop` or AppBar back; those are handled by `UiBlockerPopGuard` on each routed page instead of the bank's `PopScope` in the overlay.
- **Booking wizard error UI** (`BookingReviewPage`) shows **Retry** (calls `BookingWizardController.retryAfterError()` to re-emit `BookingWizardReady` with the same summary and traveler) and **Cancel** (same `cancelBookingWizard` delegate path as the happy path). Non-`StateError` booking failures surface the message **Booking failed**; `finishBookingWizard` keeps a broad `catch` so navigation errors do not escape while the controller already emitted `BookingWizardError`.
- **Cancel delegate target is `/app`**, not a bank-specific home URI: `cancelBookingWizard` calls `pushUriAndRemoveAll(Uri.parse('/app'))` so the traveler lands on the Trips tab after abandoning the wizard (R12).
- **Bookings routes split issued receipt vs ticket:** `/bookings/:bookingId` shows `BookingIssuedPage` (Share + Open ticket); `/bookings/:bookingId/ticket` shows the ticket detail. The list row still opens the **ticket** sub-route (R48 stack); deep links to `/bookings/:id` open the issued page first.
- **`OfflineQuoteCache.close()` on Cancel** runs explicitly in `cancelBookingWizard` before navigation; module scope teardown closes the cache via the binding `dispose:` callback (C07), not `onExit` (which only calls `BookingModuleLifecycle.onLeave()`).
- **Wizard booking ids** are synthetic `OB-QXN-QXM-11xx` from `BookingRepositoryImpl`; tickets without a fixture row render a synthetic Orbitair QXN → QXM ticket on the ticket page.
- **Share snackbar** uses a plain `SnackBar` with the fictitious `ShareDraft.message` (no bank `AppSnackBar` helper).
- **Presentation markers** on booking async surfaces use `BookingPresentationMarker` strings (`booking factory: page`, `booking async builder: module`, …) checked in tests instead of visible chrome text (R23).

## Deviations from the reference app (F4)

- **`TicketTokenMiddleware` is async** (`OrbitalAsyncMiddleware`), unlike the synchronous sketch in the port notes. It rejects the token first, then awaits `TicketCrypto`, the same shape as the bank's `CardDetailLoadMiddleware`. A rejected link never builds the crypto, and the route gets its async page factory and loading surface.
- **`TicketController` takes the resolved `TicketCrypto` and is a `lazySingleton` on the route.** Orbital builds page scopes before middlewares run, so an eager controller could not see the verified id; the middleware passes it through the module-level `TicketRequestContext`. `onReady` is synchronous because an async `onReady` keeps the binding "not ready" for the page.
- **Ticket ids use the `OB-PASS-` prefix.** A ticket id is its booking id with `PASS-` inserted, so the R49 link from the sample `OB-PASS-QXX-QXN-0312` opens the fixture booking `OB-QXX-QXN-0312`. Codes other than `QXX` are the fictitious `QXN` and `QXM`.
- **"Open ticket" on the issued receipt now opens `/tickets/OB-PASS-…`** with a token from `TicketVaultImpl`; the F3 `/bookings/:bookingId/ticket` route still exists.
- **The block message is a plain `SnackBar`** (no bank `AppSnackBar` helper). `onAfterRun` calls `clearSnackBars()` and then `removeCurrentSnackBar()`, because `clearSnackBars()` alone plays the current snackbar's 250ms exit and leaves the new one queued (Flutter `material/scaffold.dart:463`, `:405`, `material/snack_bar.dart:28`). The message therefore starts on the next frame. Its own 250ms entrance animation remains: Flutter's `ScaffoldMessenger` owns that controller and the app cannot shorten it, so the message is fully visible about 250ms after a block.
- **"Let membership expire (sample)" lives under "Demo controls" on `/lab`**, not in the premium flow. To run Flow 6 by hand: join Orbital+, open a lounge detail, push `orbitaltrips:///lab`, tap the button and go back; the guard redirects to upsell. The Lab "redirect loop" toggle is out of scope, so `PremiumGuard` has no `excludeUpsell` flag.
- **Redaction:** `route_replace` is redacted in Orbital 0.6.0 (`orbital_navigation_stack_controller.dart:425-426, 500-501, 518-519`), so the leak suspected in the port notes does not reproduce and the app needs no mitigation. No log event carries the raw URI either. Orbital does put it in `lastBlocked`: `OrbitalNavigationBlockedException` builds its message from the URI (`orbital_router/lib/src/orbital_router_exceptions.dart:103`), `OrbitalException.toString` prints that message (`orbital_core/lib/src/orbital_exceptions.dart:12`), and the engine records the exception with the raw URI (`orbital_router/lib/src/orbital_navigation_stack_controller.dart:153`). During the single synchronous `ChangeNotifier` notification when a block finishes, that value still carries the query token until `TicketTokenMiddleware` redacts it in the same notification; an engine listener registered before the middleware, or code that reads `lastBlocked` synchronously in that callback, could still see the raw token. The proper fix is `redactUri` in the exception message inside the package (tracked as **ORB-25**, target Orbital 0.7.0); this app keeps the middleware redaction and does not change it further. `TicketTokenMiddleware` also replaces `lastBlocked` with a tokenless copy when navigation ends, via the engine's public setter (R39 tests pin this). `debugSnapshot().currentUri` still shows the token of a page that did open, as the R39 tests pin.
- **`OrbitalTripsApp` disposes `sessionTimeoutController` and calls `AppRouter.disposeTripsRouter()` when it unmounts**, so host-level ticket scopes (and their 30s refresh timers) are torn down with the widget tree; the Explore page calls `.ignore()` on its weather future, so disposing `module:/explore` while `WeatherService` is pending raises no uncaught error.

### Pending manual / DevTools checks (F2)

Retention (exact keys) and the Day 3 cross-tab flow are now automated in widget tests; the items below are kept for reference, but only the DevTools Router panel visuals and device runs remain manual.

- **R37:** mid-animation pop shows exiting entries in the Router panel (badge on exiting route).
- **Retention:** open four trip details → DevTools shows `retainedPageScopes = 3`.
- **Cross-tab flow:** Trips › Vexley→Spires › Day 3 › Explore › Trips returns to Day 3 (branch stack preserved).

## Known limitations

- **Android system back:** `android:enableOnBackInvokedCallback="false"` in the manifest opts out of predictive back. On API 36 without it, system back on a pushed branch page closed the app instead of popping (`adb shell input keyevent BACK`). The package fix is tracked as ORB-26; remove the flag once it ships. Test: `test/android/android_manifest_back_test.dart`.
- **`Visits:` on the trip detail page is a one-shot marker, not a counter.** `TripDetailController.visitCount` is set to 1 on the controller's first load and never incremented; it only shows that a retained `trip:<id>` scope reuses the same controller (C01/R35). Counting re-entries is out of scope for F2.
- **The `force: true` on the refresh emit (S02) is not observable in tests.** A refresh always goes through `TripsListLoading` first, so the success state is never equal to the previous one and the flag cannot change what listeners see (QA mutant Q13 is equivalent).
- `OrbitalShellRoute` is `@experimental` (files using it carry
  `// ignore_for_file: experimental_member_use`).
- While the not-found page is showing, Orbital 0.6.0 replaces the whole page stack with
  it, so a shell underneath unmounts. Going back from not-found to a route above the
  shell (e.g. the lab) returns to a freshly mounted shell on its first tab.
- The `orbitaltrips` scheme is registered in `AndroidManifest.xml` and `Info.plist`, and
  the Dart side is tested, but no device run of a deep link is automated.
