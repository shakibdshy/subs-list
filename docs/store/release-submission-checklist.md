# Milestone 1 Release and Submission Checklist

Date: 2026-12-25

## Repository release gates

- [x] `flutter analyze` clean.
- [x] `flutter test` green (170+ tests covering domain, persistence, flows, reminders, accessibility, platform configuration).
- [x] CI matrix green for analyze/test, web + Android, macOS + iOS, Windows, and Linux.
- [x] Release web build succeeds and includes SPA fallback (`web/_redirects`).
- [x] macOS release build succeeds; real notification gateway integration smoke test passes.
- [x] iOS release build succeeds with `--no-codesign`.
- [x] Android debug build succeeds; real gateway scheduling, inexact alarm mode, and reboot rescheduling verified on emulator.
- [x] Windows and Linux release builds verified by GitHub Actions.
- [x] Privacy policy exists in-app at `/privacy` and is reachable as a public route.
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
- [ ] **iOS simulator/device:** install signed or simulator build, complete permission allow/deny flows, confirm notification delivery.
- [ ] **Windows / Linux:** launch CI-produced builds on a machine with a desktop session and confirm startup/layout.

## Manual store follow-ups

These require external accounts or signing material and are intentionally
outside repository implementation:

- [ ] Apple Developer Program enrollment, certificates/provisioning, App Store Connect record, TestFlight upload, screenshots, privacy answers, review submission.
- [ ] Google Play Console enrollment, release keystore/Play App Signing, signed AAB upload, internal testing, store listing, Data safety/content rating forms, review submission.
- [ ] Replace the draft support/contact placeholders in `docs/store/` with the final support email if required by the store forms.
- [ ] Capture final store screenshots and feature graphic on required device sizes.

## Remaining Milestone 1 blockers

None in code or configuration. The unchecked items above are account
enrollment, signing credentials, physical-device interactive checks, and
store submission actions.
