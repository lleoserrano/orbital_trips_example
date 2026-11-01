# orbital_trips_example

A fictitious travel app used as an end-to-end test bed for the
[`orbital`](https://pub.dev/packages/orbital) packages (state management + routing +
dependency injection, together with `orbital_state`, `orbital_core`, `orbital_router` and
`orbital_injector`). Each feature exists to exercise a specific Orbital capability in a
realistic app — not just to look like a complete travel app. All people, places and
bookings in the app are sample data.

This is phase **F0**: the scaffold and the shell. Feature work (itineraries, booking
wizard, tickets, premium area, lab experiments) lands in later phases.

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
only, so every cold start begins signed out.

## Dependencies (Orbital 0.6.0)

`pubspec.yaml` declares `orbital*: ^0.6.0`. Until those versions are on pub.dev, the six
packages resolve through **`dependency_overrides`** pinned to
[`flutter_getit`](https://github.com/academiadoflutter/flutter_getit) commit `febe6f8`
(branch `lleoserrano/orb-5-fixes`). The repo is private — you need GitHub access to
`academiadoflutter/flutter_getit`. `pubspec.lock` is committed (git URLs only, no local
paths).

## Navigation map

```
/onboarding → /auth (sign-in, ?redirectTo=…) → /app (shell, auth-guarded)
                                                  ├─ branch trips    (/trips)
                                                  ├─ branch explore  (/explore)
                                                  ├─ branch bookings (/bookings)
                                                  └─ branch profile  (/profile)
```

Top-level routes (outside the shell): `/lab` (debug builds, from Profile). Any other URI
renders the router's not-found page ("Lost in transit").

## What each feature does and which Orbital capability it exercises

| Feature | Routes | What it does | Orbital capability | How to validate / where in the code |
|---|---|---|---|---|
| **Onboarding** | `/onboarding` | Welcome page with the sample route line; "Get started" opens sign-in | `OrbitalPageRoute`, `context.pushNamed` | Cold start. Code: `lib/src/modules/onboarding/` |
| **Sign-in** | `/auth` | Email + passcode form, fake 2s request, inline validation | Full module layers, `StateMixin` sealed state, `queryParams['redirectTo']`, `pushNamedAndRemoveAll` | Wrong passcode shows an error. Tests: `test/src/modules/auth/` |
| **Auth gate** | `/app` | Signed-out navigation into the shell redirects to `/auth?redirectTo=…`, then back | `AuthGuardMiddleware` (`OrbitalMiddlewareResult.redirect`) once at the shell module | Deep link `/bookings` while signed out. Test: `test/auth_redirect_after_login_test.dart` |
| **Shell (4 tabs)** | `/trips`, `/explore`, `/bookings`, `/profile` | Floating pill nav bar (`TripsFloatingNavBar`); each tab is a brick-generated placeholder module | `OrbitalShellRoute` + `OrbitalShellBranchStack`, `BottomNavigationReselect` scroll-to-top on reselect, tab `pageFactory` inherited by branches | Switch tabs; re-tap a tab to scroll to top. Test: `test/src/modules/trips/trips_shell_navigation_test.dart` |
| **Sign-out** | Profile tab | Closes the session, disposes the branches, returns to `/auth` | `OrbitalShellState.disposeBranches()` via `AppShellController` | Profile → Sign out. Tests: `test/src/modules/profile/` |
| **Not found** | any unknown URI | "Lost in transit" page with "Go back" | `notFoundPageBuilder` (not-found is a result, not an exception) | Navigate to an unknown path. Test: `test/src/application/widgets/not_found_view_test.dart` |
| **Lab** | `/lab` | Debug-only placeholder (no experiments in F0) | Auth-guarded host-level module pushed from inside a branch | Profile → Open Lab (debug builds). Code: `lib/src/modules/lab/` |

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

Modules with data (`auth`, `trips`, `explore`, `bookings`, `profile`) follow this tree.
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

`onboarding` and `lab` only have `presentation/` (page, no controller), like the
reference's `splash`. The shell lives next to the trips branch, mirroring the reference's
`home/home_shell_module.dart`: `trips/trips_shell_module.dart`,
`trips/presentation/trips_shell_page.dart` and
`trips/presentation/widgets/trips_floating_nav_bar.dart`.

### `application/` layer (app-wide infra)

Everything cross-cutting lives in `lib/src/application/`: `auth` (session, shell
controller, guard), `bindings`, `data/fixtures`, `logging` (`tripsLogger`,
`AuditingScopeFactory`), `rest` (fake `RestClient`), `router` (`AppRouter.tripsRouter` via
`.routingConfig`, `OrbitalRetentionPolicy(64/64)`, global `GlobalAsyncLoadingSurface`),
`theme` and `widgets` (tab page factory, not-found, friendly/error/loading views,
`BottomNavigationReselect`, `FriendlyErrorView`). Global infra singletons are top-level `final`s
(`authSessionController`, `appShellController`, `tripsLogger`, `auditingLogStore`)
exposed to every module through `application/bindings/app_bindings.dart`.

[`main.dart`](lib/main.dart) sets `ErrorWidget.builder` to [`FriendlyErrorView`](lib/src/application/widgets/friendly_error_view.dart),
calls [`configureOrbitalDevtools`](lib/src/application/logging/orbital_devtools_bootstrap.dart)
(with `OrbitalDebugOptions(maxEventHistory: 500)` and `appId: 'Orbital Trips'`) **before**
`runApp`, so DevTools is ready before `AppRouter.tripsRouter` mounts. The production
router is built via `AppRouter.buildTripsRouter()` (DevTools bridge on by default,
`devtoolsAppId: 'Orbital Trips'`); isolated widget tests pass
`enableDevtoolsBridge: false` on their own `OrbitalRouter` instances.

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
| Full journey | `test/widget_test.dart` | `main()` → onboarding → sign-in → 4 tabs → lab → sign-out |
| Protected deep link | `test/auth_redirect_after_login_test.dart` | Cold start on `/bookings` → `/auth?redirectTo=…` → back on Bookings |
| Shell | `test/src/modules/trips/trips_shell_navigation_test.dart` | Branches stay alive across switches, reselect, sign-out disposes branches |
| Auth | `test/src/modules/auth/` | Controller states; validation, wrong passcode, keyboard submit, `redirectTo` |
| Tabs | `test/src/modules/{trips,explore,bookings,profile}/` | Labelled loader, placeholder, friendly error + retry, sign-out, lab entry |
| Infra | `test/src/application/` | Guard redirect, page factory transitions, not-found fallback, theme brand contract (WCAG AA), `tripsLogger`, `AuditingScopeFactory` (3s dispose timeout), DevTools via `configureOrbitalDevtools`, retention/async router wiring, redirect loop guard, `FriendlyErrorView`, `ErrorRetryView`, `GlobalAsyncLoadingSurface` |
| Scope harness | `test/helpers/orbital_scope_harness.dart`, used by `test/src/modules/trips/trips_page_scope_harness_test.dart` | `OrbitalScopeProvider` wrapper for widget tests: the Trips page renders data from a fake `TripsRepository` injected through the harness scope, and a failing fake drives the error → "Try again" → success path |

Shared helpers live in `test/helpers/` (`log_in.dart`, `test_router.dart`,
`orbital_scope_harness.dart`). Use `orbital_scope_harness.dart`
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

## Known limitations

- `OrbitalShellRoute` is `@experimental` (files using it carry
  `// ignore_for_file: experimental_member_use`).
- While the not-found page is showing, Orbital 0.6.0 replaces the whole page stack with
  it, so a shell underneath unmounts. Going back from not-found to a route above the
  shell (e.g. the lab) returns to a freshly mounted shell on its first tab.
- Deep links (`orbitaltrips://`) are not registered with iOS/Android yet; only the Dart
  side (`initialUri` from the platform's default route) is in place.
