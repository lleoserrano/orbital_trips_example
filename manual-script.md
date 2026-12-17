# Orbital Trips — revised manual script (standalone draft)

**Manual DevTools lanes (Leonardo):** **D02–D08** are the steps that require real Orbital DevTools UI on device/simulator (not snapshots alone). See step headings **2** (D02), **3–8** (D03–D08) under *21 revised steps* below for the full actions.

## Provenance and execution rules
Documentary revision only; **NOT EXECUTED**, applied to the repository in ORB-22 (results still NOT RUN). Baseline ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`.
Sources: original proposal excerpts `/workspace/handoff/orbital-trips-original-criteria.md`, review `/workspace/handoff/orb22-document-check.md`, and `https://github.com/lleoserrano/orbital_trips_example/blob/c35ce83d3166a32d653e910e95536d24c2441f4f/manual-script.md` plus `https://github.com/lleoserrano/orbital_trips_example/blob/c35ce83d3166a32d653e910e95536d24c2441f4f/docs/coverage-matrix.md`.
The original proposal has **13 entries**, with no numbered §6.3. The existing 21-step expansion is retained and corrected below; “added/expansion” identifies extensions, not original text.

Run full debug script on iOS simulator and Android emulator with **real Orbital DevTools UI** open; snapshots alone do not prove panels work. Record actual ref, entrypoint, OS/device, debug/release, date/time Europe/Lisbon, operator and artifact per subcase. All results start NOT RUN. Use BLOCKED if fixture/route/control/expected policy cannot be confirmed; record reason. Mark N/A only genuinely platform/build-specific subcases, never silently skip.
After **each flow/subcase**, inspect Overview/Health: zero unexpected errors. Record intentional errors separately; preserve evidence before clearing, and re-establish baseline without hiding failures. Inspect actual screen as well as Router state. Expected observations below are acceptance targets, not claims about implementation.

Debug and release are separate evidence lanes. Lab and attached DevTools checks are debug-only. Release smoke uses ordinary app flows; never assume Lab or debug bridge exists in release. Release absence checks do not replace debug manual evidence. Select current fictitious booking/trip IDs from app evidence; do not restore legacy identifiers or guess a Trips route. Confirm foreground app before any automated input; stop on app exit.

## 21 revised steps

### 1. Cold start / extension
- Ids: D01 D02
- Origin/change: Original 1; D01 candidate, D02.
- Action: Debug: cold-start the app, onboarding and login; open Orbital tab and Help.
- Screen/observable state expected: Splash → onboarding → sign-in; app id Orbital Trips; tab and Help functional.
- Panel/evidence: Overview/Health: no errors; Help and extension identification. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 2. Login with return to destination
- Ids: R17
- Origin/change: Original 3; expanded: detail, not list only.
- Action: With session ended, open deep link of a currently identified fictitious booking; authenticate. Do not invent ID/route.
- Screen/observable state expected: Resumes detail of selected booking, not list only. If fixture/URI not identified, BLOCKED.
- Panel/evidence: Router: URI, stack/history; screenshot of detail. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 3. Stacks and reselect
- Ids: R43 R48
- Origin/change: Original 4; added explicit reselect.
- Action: Open subpages in tabs, switch and go back; tap active tab again.
- Screen/observable state expected: Each stack preserved; reselect returns to tab root, no not-found.
- Panel/evidence: Router: stack per branch before/after. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 4. Retention
- Ids: D04 R35
- Origin/change: Original 5; D04/R35.
- Action: Open four distinct fictitious trips consecutively.
- Screen/observable state expected: Router shows only three retained page scopes, with oldest released; document divergence, do not dismiss via ORB-27.
- Panel/evidence: Router retainedPageScopes; Scopes; screenshot. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 5. Day 3 and back
- Ids: R50
- Origin/change: Original 4/10; R50.
- Action: Trips → detail → Day 3 → Explore → Trips; Android: system back twice; iOS: back via UI/gesture when applicable.
- Screen/observable state expected: Returns to Day 3; back goes day → detail → list, no scope errors.
- Panel/evidence: Router stack/history and recording; distinguish Android back from iOS navigation. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 6. Exiting during pop
- Ids: D04 R37
- Origin/change: Original 12; R37.
- Action: With Router open, pop and observe during animation.
- Screen/observable state expected: Exiting entry visible during transition and removed after; do not treat final snapshot as proof of animation.
- Panel/evidence: Router exitingEntries/badge; recording synchronized with panel. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 7. Explore loading
- Ids: D05 I05
- Origin/change: Original 13/observations; I05/D05.
- Action: Open Explore from state that triggers loading; observe Scopes and Bindings.
- Screen/observable state expected: WeatherService goes pending → ready; scope and binding identifiable. If too fast, record lack of proof, not presumed PASS.
- Panel/evidence: Scopes + Bindings, search WeatherService; recording of intermediate state. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 8. Wizard and back during block
- Ids: R09 R20
- Origin/change: Current expansion 8; added block risk; R09/R20.
- Action: Trips → Book this trip; verify summary, fill fictitious name and Continue to review. During identified async block, try Android back and applicable iOS gesture/UI.
- Screen/observable state expected: Correct trip summary; price lock completes and review opens. While state declares blocksPop, back does not exit; after unblock navigation responds again. Policy/state not identified: BLOCKED, do not invent contract.
- Panel/evidence: Scopes: module:/booking creation; Router/middlewares; Events in order; recording of block and final screen. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 9. Cancel
- Ids: D03 R06
- Origin/change: Original 6; D03/R06.
- Action: Review → Cancel, with Scopes and Events open.
- Screen/observable state expected: Real Trips screen, no Lost in transit; confirm real route at execution, do not assume /app/trips. module:/booking scope disappears; module_exit recorded.
- Panel/evidence: Scopes before/after + Events module_exit; capture of Trips screen. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 10. Finish and Share
- Ids: R12 C07
- Origin/change: Current expansion 10.
- Action: Book again; Finish → Share → Open ticket, via existing controls.
- Screen/observable state expected: Booking/receipt completed, share/draft available and ticket opened, no exceptions; verifying URI alone is not enough.
- Panel/evidence: Recording of real screens; Scopes booking release; Events and Health. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 11. Valid ticket → booking via deep link
- Ids: R38 R39
- Origin/change: Original 7 and 8; added explicit R49.
- Action: Open orbitaltrips:///tickets/OB-PASS-QXX-QXN-0312?token=s3cr3t-qr using adb/simctl on appropriate platform. With ticket open, open deep link of confirmed current fictitious booking, do not invent ID.
- Screen/observable state expected: Ticket opens; logs redact query. Then, Bookings tab and correct detail; pages above shell removed. Verify Back does not reopen residual ticket.
- Panel/evidence: Router stack/history before/after; ticket Scopes without token; Events without secret. Raw snapshot local only, with full URI expected; sanitize copy. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 12. Invalid token
- Ids: R16
- Origin/change: Original 7; R16.
- Action: Open same ticket with token=wrong.
- Screen/observable state expected: Invalid or expired ticket message; previous screen preserved; no leakage in logs/events.
- Panel/evidence: Router block; Events; screenshot of message and preserved screen. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 13. Premium: expiry and reactivation
- Ids: R18 R36
- Origin/change: Original 9; current expansion R36.
- Action: Without premium, open lounges → upsell → Join → lounge. Debug: use Lab expiry control and return via back to reactivate scope/guard; confirm real path/controls. Restore membership via existing UI and return to lounge.
- Screen/observable state expected: Without premium: upsell; after Join: lounge; after expiry: back/reactivation runs guard again and redirects to upsell; after restore: lounge accessible. Do not confuse scope reactivation with subscription reactivation.
- Panel/evidence: Router middleware/redirect/stack; Events; recording. Release: normal paths only; expiry without confirmed release mechanism stays BLOCKED, never assume Lab. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 14. Not-found and Go back
- Ids: R29
- Origin/change: Original 10; current expansion.
- Action: Open orbitaltrips:///viagens from Explore; repeat from Trips; use Go back.
- Screen/observable state expected: Lost in transit; returns to valid screen, no new not-found. Record effective destination by origin; expected destination policy not proven in documentation, do not declare correct return always to Trips.
- Panel/evidence: Router history and recording of both paths. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 15. Startup failure and Retry
- Ids: R30
- Origin/change: Original 2; added Lab button exercise.
- Action: Debug: Lab → Fail startup; also validate deep link /splash?failStartup=1 as distinct path; Try again/Retry.
- Screen/observable state expected: Startup error page; retry completes functional startup without stuck state or repeated failure from residual state. Release: Lab absent; forced failure only if release mechanism confirmed, otherwise BLOCKED.
- Panel/evidence: Error screen → real startup; Router/Events; Health with identified intentional error and recovery. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 16. Offline map
- Ids: R31 C24
- Origin/change: Original 10; R31/C24.
- Action: Explore → Offline map.
- Screen/observable state expected: No connection toast; Explore remains; trip_sync_failure visible.
- Panel/evidence: Events logError and Router lastError; Health: classify only intentional error and do not hide new errors. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 17. Back at root
- Ids: R32
- Origin/change: Original 10; R32.
- Action: Android: at Trips root, physical/system back. Cancel exit and repeat accepting if safe. iOS: observe only applicable navigation, do not claim Android back test.
- Screen/observable state expected: Exit Orbital Trips? dialog; cancel keeps app functional; accept closes app per contract to confirm. Stop automation/taps immediately on exit.
- Panel/evidence: Android recording and Router. iOS: NOT RUN initially; mark N/A only Android physical back subcase, with reason. Check Health after the flow.
- P-4 note (Luci/Leonardo, Android predictive back; added for Orbital 0.6.0, X01): the router passes `canHandlePopRoute` = `AppExitCoordinator.canHandleRootPop` (exit confirmation on by default), so at Trips root the app claims back and the system must show the Exit Orbital Trips? dialog, **not** the back-to-home preview. Predictive back previews only render when `android:enableOnBackInvokedCallback="true"` (the manifest currently sets `false`) on Android 14+ with the system setting on; record the flag value per run. Subcase "exit confirmation off" (a debug build with `buildTripsRouter(canHandlePopRoute: () => false)`): a back swipe at root shows the back-to-home preview and no dialog. Deep links first climb routed ancestors (e.g. `/lab/router-state` → `/lab` → `/trips`) with no dialog (BUG-2, X02). Result: **NOT RUN**.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 18. Settings Cupertino
- Ids: R27 C19
- Origin/change: Original 11; R27/C19.
- Action: Profile → Settings → Privacy; navigate to subpage and back; change preset.
- Screen/observable state expected: Real Cupertino visual transition, there and back; preset changes and effect on logger observable. Page type alone does not prove animation.
- Panel/evidence: Transition recording; Events/logging; Health. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 19. Entrypoint Cupertino
- Ids: R28
- Origin/change: Original 11; R28.
- Action: Run lib/main_cupertino.dart in debug; repeat representative navigation including Settings and ticket/booking flow.
- Screen/observable state expected: Same functional tree in CupertinoApp, no broken Material dependency; record exactly paths taken, not all by inference.
- Panel/evidence: Recording and entrypoint/build identification; Health. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 20. Lab: loop/config; release separation
- Ids: R21 R40
- Origin/change: Original 9/11; R21/R40; added release control.
- Action: Debug: Simulate loop; observe chain; switch config outside/inside shell via existing controls. Release: use identified build and try access to /lab; do not use Lab for remainder of release session.
- Screen/observable state expected: Intentional loop produces toast/router_last_error; record observed chain and count, do not require exactly four redirects. Config rejects inside and applies outside shell. Release: Lab/debug controls unavailable; absence response depends on implementation, do not invent route.
- Panel/evidence: Router redirect chain/middlewares, Health and Events; separate debug recording and release build proof. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

### 21. Full DevTools and logout
- Ids: D06 D07 D08
- Origin/change: Original 12/13; added logout, Resume and explicit sanitization.
- Action: Before clearing, search Events and save order module_enter → middleware_* → module_exit for known flow, without tokens. Exercise manual Refresh, auto-refresh (2s per original inventory), Pause and Resume; Copy snapshot; Clear events. Profile → Sign out.
- Screen/observable state expected: Search works; refresh updates; Pause suspends polling and Resume resumes; JSON copied; Clear clears. Logout shows unsigned state and removes branch scopes. Verify Health after logout.
- Panel/evidence: All panels: Overview/Health, Help, Scopes, Router, Bindings, Events; recording and sanitized JSON. Keep raw local only; remove tokens/sensitive URIs from copy; do not attach/publish automatically. Check Health after the flow.
- iOS: **NOT RUN**; Android: **NOT RUN**. Separate debug/release subcases and entrypoints: **NOT RUN** where applicable.
- Planned ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`; actual ref/build/entrypoint: **to be filled in**.
- Artifact: **none**; recording/capture/sanitized log and result per subcase: **to be filled in**.

## Prioritized focused session (not completion)
1. Debug Android/iOS: 8–10 wizard + block/back + Cancel/Finish, 11 ticket→booking, 3/5 reselect/stacks, 21 logout/scopes. Capture final screens and panel evidence together.
2. 13 expiry/reactivation, 15 Retry, 18 Cupertino subpage, 17 Android root back. Then 7/20/21 for pending→ready, redirect chain and remaining DevTools controls; inspect Health throughout.
3. Separately identify release build, check Lab absent and ordinary flows; do not attempt debug control sequences there.
This focused pass only triages high-risk gaps. Closure still requires full adjusted script on **both** platforms, recordings and documented results for every applicable subcase. Preserve reusable evidence tied to exact ref; do not repeat the whole automated suite solely for documentation.

## Closure / evidence log
Per subcase record: step, platform/device/OS, debug/release, entrypoint, actual ref, timestamp Europe/Lisbon, result NOT RUN/BLOCKED/FAIL/PASS (only after observation), actual screen, panel observation, artifact path, operator, residual issue.
Attach the existing verified coverage report to ORB-22 through a separately authorized action; establish its ref and scope before relying on it. Sanitized recordings/snapshots must also be available. This document authorizes **no merge**, issue closure, upload or repository change.
