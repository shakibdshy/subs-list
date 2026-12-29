# Apple App Store Metadata Draft

Draft for **Subs List** — Milestone 1 (version 0.1.0, build 1).

## App identity

- **App name:** Subs List
- **Bundle ID:** `com.subslist.app`
- **Primary language:** English (U.S.)
- **Category:** Finance (secondary: Productivity)
- **Price:** Free
- **In-app purchases / subscriptions:** None
- **Age rating:** 4+ (no objectionable content, no user-generated content, no ads)

## Listing copy

**Subtitle (30 characters max):**
Track renewals privately

**Promotional text (170 characters max):**
Know what your subscriptions cost every month and year, and never miss a renewal. Local-only, no account, no ads, no tracking.

**Description:**

Take control of your recurring subscriptions without an account.

Subs List is a local-first subscription tracker for Android, iOS, macOS, web, Windows, and Linux. Add the services you pay for, see accurate Monthly and Yearly Totals, and get reminded before each renewal.

- Track unlimited subscriptions with custom billing cycles (weekly, monthly, quarterly, every 6 months, yearly, or fully custom).
- See Monthly and Yearly Equivalents for every subscription and totals for your active subscriptions in one base currency.
- Search, filter by status or category, and sort by next renewal, name, or monthly cost.
- Configure per-subscription renewal reminders with a lead time from 0 to 60 days.
- Receive local renewal notifications on Android, iOS, and macOS, with optional generic text for privacy.
- On Windows, Linux, and web, see Due Soon and upcoming renewal indicators in-app while the app is open.
- Switch between light, dark, and system themes.

Privacy is built in. Your data stays on your device. There are no accounts, no analytics, no tracking, no advertising SDKs, and no network calls. Milestone 1 has no backup or export. On Android, iOS, and macOS, data is protected by the OS app sandbox and device encryption where available; on Windows/Linux by your OS account and disk encryption if enabled; and on web by browser origin storage and device security. There is no app-level encryption or biometric/PIN app lock yet.

**Keywords (100 characters max):**
subscription,tracker,renewal,reminder,budget,expense,recurring,bills,subscriptions

**Support URL:** `https://subs-list.pages.dev/support`

**Marketing URL:** `https://subs-list.pages.dev`

**Privacy Policy URL:** `https://subs-list.pages.dev/privacy`

## App Privacy disclosures

- **Data Not Collected:** Subs List does not collect data from this app.
- Data entered by the user is stored locally on the device/browser and is not transmitted to the developer or third parties.
- No tracking, advertising, analytics, or crash-reporting SDKs are included.
- Notifications are local notifications; no remote push notification server is used.
- User data is not backed up by Subs List in Milestone 1. Uninstalling the app or clearing browser storage deletes it.

## Export compliance

- The app uses only OS-provided storage and local notifications. No custom or non-exempt encryption is implemented. Set `ITSAppUsesNonExemptEncryption` to `NO` in App Store Connect after confirming with the release checklist.

## Required assets

- **App icon:** 1024×1024 PNG without transparency (generated in `ios/Runner/Assets.xcassets/AppIcon.appiconset`).
- **iPhone screenshots:** 6.7-inch and 6.5-inch display sets (required) — capture Home, Subscriptions, Add/Edit, Detail, and Settings.
- **iPad screenshots:** 13-inch display set if iPad multitasking is enabled for the target; otherwise restrict the app to iPhone in App Store Connect.
- **App previews:** optional.

## Manual follow-ups (outside repository automation)

- [ ] Enroll in the Apple Developer Program and accept agreements.
- [ ] Create the App Store Connect app record for `com.subslist.app`.
- [ ] Create signing certificates and provisioning profiles; configure Xcode signing for the release archive.
- [ ] Archive and upload the release build to App Store Connect / TestFlight.
- [ ] Capture final screenshots on required iPhone (and iPad, if enabled) sizes.
- [ ] Enter the metadata above, privacy policy URL, and App Privacy answers.
- [ ] Submit for App Review and respond to reviewer notes.
