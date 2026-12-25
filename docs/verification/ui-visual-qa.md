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

Production deployment at `https://subs-list.pages.dev` was also verified:

- `/privacy` loads the public privacy policy before onboarding and links back
  into the app.
- `/subscriptions` deep-links to the Subscriptions tab after reload.
- A created Subscription and its totals persist across a full reload.
- Browser network inspection confirmed all requests stay on `subs-list.pages.dev`
  (local CanvasKit and bundled Roboto; no gstatic/CDN requests).
- `/support` loads publicly before onboarding, showing the support email and
  GitHub profile, and links back into the app.

No clipping, overflow, or misaligned surfaces were observed.

## Other targets

- **macOS**: release build succeeds; real notification contract integration
  smoke test ran on macOS. Interactive screen capture is unavailable in the
  headless environment. Desktop launch uses a teal native window background
  followed by the branded in-app loading screen with the splash logo; native
  launch-screen assets are configured on Android, iOS, and web.
- **Android**: debug build succeeds; real gateway scheduling, inexact alarm
  window, and reboot rescheduling verified on emulator-5554, and the installed
  app was launched for smoke testing.
- **iOS**: release build (no codesign) succeeds.
- **Windows/Linux**: release builds verified by the GitHub Actions matrix.

## Automated accessibility evidence

`test/features/accessibility/accessibility_test.dart` verifies Android tap
target and labeling guidelines on Home, Subscriptions, Subscription detail,
Settings, and the Add Subscription form (including Due Soon states); checks
screens and onboarding at 2.0 text scale and 320px compact phone width for
overflow; checks the 1280px NavigationRail wide layout in dark theme at 0.9
text scale; and asserts semantic labels for search, filters, Privacy & about,
and navigation. `test/app_theme_test.dart` verifies WCAG text contrast ratios
(>= 4.5) for light and dark color schemes. `test/app_startup_error_test.dart`
covers recovery screens in landscape at 2.0 text scale. Web viewport meta
allows pinch zoom and removes the native splash on first Flutter frame.
