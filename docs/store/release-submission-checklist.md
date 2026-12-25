# Milestone 1 Release and Submission Checklist

Date: 2026-12-25

## Repository release gates

- [x] `flutter analyze` clean.
- [x] `flutter test` green (185 tests covering domain, persistence, flows, reminders, accessibility, platform configuration).
- [x] CI matrix green on commit `06c4a8b` (analyze/test, web + Android, macOS + iOS, Windows, Linux). On `7c65508` four of five jobs were green; the combined Android job ran out of runner disk after adding the release AAB build. Commit `6b65d6c` splits web and Android into separate jobs, but the GitHub Actions run for that commit could not start because of an account billing/spending-limit block (manual follow-up: resolve GitHub Actions billing, then rerun CI).
- [x] Release web build succeeds with local CanvasKit and bundled Roboto (`flutter build web --release --no-web-resources-cdn`) and includes SPA fallback (`web/_redirects`). Browser network check confirmed all requests are same-origin to `subs-list.pages.dev` (no gstatic/CDN requests).
- [x] macOS release build succeeds; real notification gateway integration smoke test passes.
- [x] iOS release build succeeds with `--no-codesign`.
- [x] Android debug build and release AAB build succeed; real gateway scheduling, inexact alarm mode, and reboot rescheduling verified on emulator.
- [x] Windows and Linux release builds verified by GitHub Actions (desktop launch smoke test is not available on this macOS host; noted as deferred).
- [x] Privacy policy exists in-app at `/privacy` and is reachable as a public route; public support page exists at `/support` and returned 200 on production.
- [x] App icon, splash screen, and "Subs List" display name configured for all targets.
- [x] Accessibility guidelines and 2.0 text-scale overflow tests pass for key screens.
- [x] Web visual QA completed on the release build (see `docs/verification/ui-visual-qa.md`).
- [x] Reminder platform verification recorded in `docs/verification/renewal-reminders-manual-verification.md`.

## Cloudflare Pages deployment

- [x] Wrangler configuration exists (`wrangler.toml`, project `subs-list`, output `build/web`).
- [x] Production deployment uses SPA fallback so `/privacy` and `/subscriptions` deep links load the app.
- [x] Deployed to Cloudflare Pages and verified deep links and browser persistence:
  - URL: `https://subs-list.pages.dev`
  - Deep links: `/`, `/subscriptions`, `/settings`, `/privacy` (all return the SPA)
  - `/privacy` is reachable before onboarding and links back into the app.
  - Persistence: Subscription data survives page reload in a normal browser session.

## Final smoke test on available targets

- [x] **Web (production URL):** onboarding, add/edit Subscription, Home totals, Subscriptions list, Settings, `/privacy` deep link, and reload persistence verified in Chrome.
- [x] **macOS:** release build launches; real notification contract test scheduled, listed, and cancelled a notification.
- [x] **Android emulator:** real notification alarm scheduled with inexact window; reboot rescheduled pending reminder.
- [x] **Chrome (local release build):** onboarding through Settings visual QA and persistence check.
- [ ] **iOS simulator/device:** interactive permission/delivery smoke was not executed on this host; release simulator/device build compiles and iOS launch assets are configured. Deferred to final manual device QA.
- [ ] **Windows / Linux:** CI builds pass; launch smoke could not be executed on this macOS-only host and is deferred to a Windows/Linux desktop session.

## Manual store follow-ups

These require external accounts or signing material and are intentionally
outside repository implementation:

- [ ] Apple Developer Program enrollment, certificates/provisioning, App Store Connect record, TestFlight upload, screenshots, privacy answers, review submission.
- [ ] Google Play Console enrollment, release keystore/Play App Signing, signed AAB upload, internal testing, store listing, Data safety/content rating forms, review submission.
- [ ] Capture final store screenshots and feature graphic on required device sizes.

## Remaining Milestone 1 blockers

No code or configuration blockers remain. Deferred items are explicitly
manual: account enrollment, signing credentials, store submission, iOS
device interactive permission/delivery QA, Windows/Linux desktop launch QA,
and the remaining physical-device reminder checks.
