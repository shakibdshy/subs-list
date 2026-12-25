# UI Visual QA

Date: 2026-12-25

## Web (Chrome, release build served locally)

Verified at 1280x900 in a real browser session:

- Onboarding: themed teal branding, Base Currency selector, local-only
  disclosure, Get started action.
- Add Subscription form: all fields, date picker, category suggestions,
  reminder toggle and lead time render cleanly.
- Subscriptions list: search, Status/Category/Sort filters, Due Soon chip,
  status chip, and responsive navigation rail.
- Home: Monthly/Yearly total cards, Next Renewal card with Due Soon badge,
  Upcoming Renewals list, View all Subscriptions.
- Settings: theme chips, Base Currency, default reminder lead time, in-app
  reminder platform note, notification details toggle, Privacy & about.
- Persistence: reloading the page preserved the created Subscription and
  totals (browser storage working in a normal session).

No clipping, overflow, or misaligned surfaces were observed.

## Other targets

- **macOS**: release build succeeds; real notification contract integration
  smoke test ran on macOS. Interactive screen capture is unavailable in the
  headless environment.
- **Android**: debug build succeeds; real gateway scheduling, inexact alarm
  window, and reboot rescheduling verified on emulator-5554.
- **iOS**: release build (no codesign) succeeds.
- **Windows/Linux**: release builds verified by the GitHub Actions matrix.

## Automated accessibility evidence

`test/features/accessibility/accessibility_test.dart` verifies Android tap
target and labeling guidelines on Home, Subscriptions, Subscription detail,
Settings, and the Add Subscription form; checks screens and onboarding at 2.0
text scale for overflow; and asserts semantic labels for search, filters,
Edit Subscription, Privacy & about, and navigation.
