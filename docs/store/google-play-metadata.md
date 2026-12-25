# Google Play Store Metadata Draft

Draft for **Subs List** — Milestone 1 (version 0.1.0, versionCode 1).

## App identity

- **App name:** Subs List
- **Application ID:** `com.subslist.app`
- **Category:** Finance
- **Price:** Free
- **Ads:** No
- **In-app purchases:** None
- **Content rating:** Everyone / PEGI 3 (no ads, no user-generated content, no data sharing)
- **Target audience:** General users managing personal subscriptions

## Listing copy

**Short description (80 characters max):**
Track subscriptions, renewals, and monthly costs privately on your device.

**Full description (4000 characters max):**

Take control of your recurring subscriptions without an account.

Subs List is a local-first subscription tracker for Android and all your devices. Add the services you pay for, see accurate Monthly and Yearly Totals, and get reminded before each renewal.

- Track unlimited subscriptions with preset or custom billing cycles (weekly, monthly, quarterly, every 6 months, yearly, or custom).
- See Monthly and Yearly Equivalents for every subscription and the totals for active subscriptions in one base currency.
- Search subscriptions, filter by Active/Paused/Canceled status or category, and sort by next renewal, name, or monthly cost.
- Configure renewal reminders per subscription with a lead time of 0–60 days.
- Receive local renewal notifications on Android with optional generic notification text for privacy.
- See Due Soon and upcoming renewal indicators in-app on every platform.
- Switch between light, dark, and system themes.

Privacy is built in. Your data stays on your device. There are no accounts, no analytics, no tracking, no advertising SDKs, and no network calls. Milestone 1 has no backup or export. Your data is protected by the Android app sandbox and device encryption; there is no app-level encryption or biometric/PIN app lock yet.

**Support URL:** `https://github.com/shakibdshy/subs-list/issues`

**Privacy Policy URL:** `https://subs-list.pages.dev/privacy`

**Contact email:** Add the developer support email in Play Console before submission (manual follow-up).

## Data safety

- **Data collected:** None.
- **Data shared:** None.
- **Data stored on device:** Subscription details, prices, cycles, dates, categories, notes, reminder settings, base currency, theme, and notification preferences are stored locally in the app database.
- **Encryption in transit:** Not applicable — the app makes no network requests and transmits no user data.
- **Data deletion:** Users can delete any Subscription in the app. Uninstalling the app removes the local database.
- **Data safety form notes:** No analytics, tracking, advertising, or crash-reporting SDKs are included. Android local notifications use the `POST_NOTIFICATIONS` permission; reminders are scheduled with inexact alarms and require no exact-alarm permission. `RECEIVE_BOOT_COMPLETED` is used only to reschedule pending local reminders after reboot.

## Store listing assets

- **App icon:** 512×512 PNG, 32-bit, no transparency.
- **Feature graphic:** 1024×500 PNG/JPG.
- **Phone screenshots:** at least 2 (up to 8) at 16:9 or 9:16; capture Home, Subscriptions, Add/Edit, Detail, and Settings.
- **7-inch / 10-inch tablet screenshots:** optional; the responsive layout supports tablets.
- **App access:** No login required.

## Release configuration

- Build the Play bundle with `flutter build appbundle --release`.
- Configure a release keystore / Play App Signing upload key before uploading. The repository currently builds with the debug signing config for local verification only.
- Verify `compileSdk = 37`, `minSdk`/`targetSdk` as currently configured in `android/app/build.gradle.kts`, and core library desugaring enabled for the notifications plugin.

## Manual follow-ups (outside repository automation)

- [ ] Enroll in the Google Play Console and accept agreements.
- [ ] Create the Play Console app record for `com.subslist.app`.
- [ ] Create a release keystore and configure upload signing (or enroll in Play App Signing).
- [ ] Upload the signed AAB to internal testing, then run the final device smoke test.
- [ ] Capture phone/tablet screenshots and feature graphic.
- [ ] Complete Data safety, content rating, target audience, and ads declarations.
- [ ] Add support email, enter listing copy, and submit for review.
