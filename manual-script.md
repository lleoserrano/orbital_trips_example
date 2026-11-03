# Manual test script: Orbital Trips

Run on an iOS simulator **and** an Android emulator with `fvm flutter run` and the
DevTools **Orbital** tab open. Sign in with any email and passcode `123456`.
Each line is an action and its expected result. File failures with the step number.

The steps follow the ORB-15 to ORB-22 acceptance criteria. The proposal's own 21-step
list (section 6.3) was not available when this was written: compare before relying on it.

| # | Ids | Action | Expected |
|---|---|---|---|
| 1 | D02 | Cold start, open Overview/Health | Splash → onboarding → sign-in, no errors in Health, app id `Orbital Trips` |
| 2 | R17 | Deep link `orbitaltrips:///bookings` signed out, then sign in | Returns to Bookings |
| 3 | R43 R48 | Switch tabs and push inside each | Each tab keeps its own stack |
| 4 | D04 R35 | Trips › open 4 trips › Router panel | `retainedPageScopes` is 3 (see ORB-27) |
| 5 | R50 | Trip › Day 3 › Explore › Trips, then system back twice | Stays on Day 3; back goes day → detail → list |
| 6 | D04 R37 | Pop during the transition with the Router panel open | Exiting entry shows its badge (see ORB-27) |
| 7 | D05 I05 | Open Explore with the Bindings panel open | `WeatherService` goes pending → ready |
| 8 | R09 R20 | Trip › Book this trip › name › Continue | Trip summary shown; price lock runs; review opens |
| 9 | D03 R06 | Review › Cancel with Scopes and Events open | Trips list; `module:/booking` gone; `module_exit` logged |
| 10 | R12 C07 | Book again › Finish › Share › Open ticket | Receipt, share draft, ticket; no exceptions |
| 11 | R38 R39 | `adb shell am start` / `xcrun simctl openurl` `orbitaltrips:///tickets/OB-PASS-QXX-QXN-0312?token=s3cr3t-qr` | Ticket opens; logs show `?<redacted>`; snapshot has the full URI |
| 12 | R16 | Same link with `token=wrong` | "Invalid or expired ticket"; page kept |
| 13 | R18 R36 | Profile › Orbital+ lounges › Join › lounge | Upsell first, then lounge; expired membership returns to upsell on back |
| 14 | R29 | Deep link `orbitaltrips:///viagens` | "Lost in transit"; Go back works |
| 15 | R30 | Deep link `orbitaltrips:///splash?failStartup=1` › Try again | Startup error page, then a working start |
| 16 | R31 C24 | Explore › Offline map | "No connection" toast; `trip_sync_failure` in Events |
| 17 | R32 | Android: system back at the Trips root | "Exit Orbital Trips?" dialog |
| 18 | R27 C19 | Profile › Settings › Privacy › change preset | Cupertino transition; logger preset changes |
| 19 | R28 | Run `lib/main_cupertino.dart` | Same flows under `CupertinoApp` |
| 20 | R21 R40 | Lab › Redirect loop › Simulate loop; Routing config › Swap config, in and out of the shell | Toast and `router_last_error`; refused in the shell, applied outside |
| 21 | D06 D07 D08 | Events › Clear; Refresh, auto-refresh, Pause; Copy snapshot | Events clear; refresh controls work; snapshot JSON copied |

## Run log

| Date | Platform | Steps | Result | By |
|---|---|---|---|---|
