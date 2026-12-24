# Subs List — Milestone 1 Design

- **Date:** 2026-12-24
- **Status:** Design approved; specification ready for user review
- **Project root:** `/Users/shakib/Documents/Programming/Products/subs_list`
- **Working app identifier:** `com.subslist.app`
- **App display name:** Subs List

## 1. Overview

Subs List is a cross-platform subscription manager built with Flutter. The long-term product is a full subscription manager with tracking, reminders, analytics, multi-currency, household sharing, and imports.

Milestone 1 is the first usable release: a local-first subscription tracker with custom billing cycles, renewal reminders, and monthly/yearly spending totals. The public launch gate is the Apple App Store, Google Play, and the web. macOS is built and verified locally, while Windows and Linux builds are verified through GitHub Actions CI; desktop store submissions follow after Milestone 1. Milestone 1 is a store-ready milestone, not submission-gated: Apple and Google account enrollment, signing credentials, and actual store submission are manual follow-ups outside implementation. Milestone 1 is free, with no ads or monetization.

### Goals

- Let a user add and manage recurring subscriptions without creating an account.
- Show accurate monthly and yearly costs and upcoming renewals.
- Send renewal reminders on platforms that support scheduled local notifications.
- Work offline and keep all data on-device.
- Ship one Flutter codebase for Android, iOS, web, macOS, Windows, and Linux.
- Establish clean boundaries so analytics, multi-currency, and cloud sync can be added later without rewriting the core.

### Non-goals for Milestone 1

- Cloud accounts, sync, or household sharing.
- Spending charts and analytics beyond the headline totals.
- Multi-currency conversion or per-subscription currencies.
- Importing from email, bank statements, or CSV.
- Data export or backup. The absence of backup is disclosed in-app and in store copy.
- App-level database encryption or biometric app lock.
- Monetization, ads, or paywalls.
- Background-scheduled reminders on Windows, Linux, and web.
- UI localization beyond English. Strings are structured so localization can be added later.

## 2. Product Scope and UX

### Platforms and responsiveness

Milestone 1 keeps one Flutter codebase for Android, iOS, web, macOS, Windows, and Linux. The public launch gate is the Apple App Store, Google Play, and the web. macOS is built and verified locally, while Windows and Linux builds are verified through GitHub Actions CI; desktop store submissions follow after Milestone 1.

Windows and Linux are not buildable on macOS, so the codebase must avoid platform-specific assumptions that would break those targets. All six targets receive the same responsive UI and local database behavior.

Navigation and layout adapt to screen size:

- **Phones:** bottom navigation bar with Home, Subscriptions, and Settings; floating action button for adding a subscription.
- **Tablets and desktop:** navigation rail with the same destinations; content constrained to a comfortable maximum width.
- **Wide screens:** single-column content areas rather than stretching cards across the full window.

The UI uses Material 3 with light, dark, and system themes, a calm teal/emerald palette seeded from `#0F766E`, soft neutral surfaces, generous spacing, and the system font. The app icon uses a rounded list/stack motif. Copy is English in Milestone 1. Date and currency formatting follow the device locale via `intl`. Colors and text styles must meet accessible contrast and text-scaling expectations.

### Onboarding

1. Welcome screen explaining that Subs List tracks subscriptions and renewals privately on the device.
2. Base currency selection from a searchable list of ISO 4217 currencies, defaulting to the device locale's currency when available. Currency display uses code and symbol.
3. A short local-only disclosure states that data is stored on the device, is not backed up, and is lost if the app is uninstalled or browser storage is cleared.
4. Onboarding completes and is persisted. No notification permission is requested during onboarding.

Notification permission is requested later, contextually, when the user first saves a reminder-enabled subscription or enables reminders on an existing one (see Section 5).

### Home

- Shows the monthly total and yearly total for all active subscriptions, formatted in the base currency.
- Shows the next renewal card for the active subscription with the earliest `nextRenewalDate`.
- Shows up to five upcoming active subscriptions ordered by nearest renewal date, with a control to view all subscriptions.
- A subscription displays a **Due soon** badge when reminders are enabled and today falls between `nextRenewalDate - reminderDaysBefore` and `nextRenewalDate`, inclusive.
- Empty state explains how to add the first subscription and provides an add action.
- When there are no active subscriptions but paused or canceled ones exist, totals show zero and the empty state points the user to the Subscriptions tab.

### Subscriptions list

- Search matches subscription name, category, and notes (case-insensitive).
- Filters include status (all, active, paused, canceled) and category (all or a selected category). Status defaults to all. Category matching is case-insensitive; whitespace is trimmed and collapsed, and variants such as `entertainment` and `Entertainment` appear as one merged label in filters and suggestions, using the casing of the most recently saved subscription with that normalized value. Milestone 1 has no category management UI.
- Sorting options: next renewal date ascending (default), name ascending, and normalized monthly cost descending. Canceled subscriptions with no next renewal date sort after dated subscriptions in next-renewal order.
- Each row shows name, optional category, price with cycle label, normalized monthly cost, next renewal date (or “—” for canceled subscriptions), and a status chip.
- Paused and canceled subscriptions are visually distinct from active ones.
- Empty states exist for no subscriptions and for no search/filter matches, with a clear-filters action in the latter.

### Add and edit subscription

Required fields:

- **Name:** non-empty after trimming.
- **Price:** zero or positive; entered in the base currency. Parsing strips spaces and currency symbols, then accepts digits plus at most one decimal separator matching the device locale; thousands grouping is rejected. Input with more fractional digits than the base currency supports is rejected. Stored as integer minor units.
- **Billing cycle:** one of weekly, monthly, quarterly, every 6 months, yearly, or custom. Custom accepts an interval count of at least 1 days, weeks, or months.
- **Next renewal date:** local calendar date, today or later. Required for active or paused subscriptions; canceled subscriptions have no next renewal date.

Optional fields:

- **Category:** optional free text with suggestions (Entertainment, Productivity, Utilities, Health, Other). Values are trimmed and whitespace-collapsed, and comparisons are case-insensitive. Milestone 1 has no add/rename/delete category management.
- **Reminder:** enabled by default; lead time from 0 to 60 days, initialized from the settings default (3 days). A lead time of 0 means the renewal day.
- **Status:** active, paused, or canceled; defaults to active.
- **Notes:** free text.

Date and cycle behavior on save:

- On create, `anchorDate` and `nextRenewalDate` both equal the chosen next renewal date.
- On edit, the displayed next renewal date is the user's authoritative date. Changing either the next renewal date or the billing cycle sets both `anchorDate` and `nextRenewalDate` to the displayed next renewal date (re-anchoring the schedule). If neither changes, both remain unchanged.
- Setting status to canceled clears `nextRenewalDate`, hides or disables the date field, and stops the schedule. Reactivating a canceled subscription requires choosing a new next renewal date; saving re-anchors the schedule to that date.
- Changing the cycle or renewal date, or reactivating a canceled subscription, triggers reminder resynchronization.

### Subscription detail

- Displays all stored fields and derived monthly/yearly equivalents.
- Actions: Edit, Pause/Resume (for active or paused records), Mark canceled, and Delete.
- Pausing keeps the renewal schedule advancing but excludes the subscription from totals and reminders. Resuming shows the normalized next future renewal.
- Mark canceled sets status to canceled, clears the next renewal date, and cancels its pending reminders. Canceled subscriptions show no next renewal date and can be reactivated through Edit by choosing a new one.
- Delete asks for confirmation, permanently removes the record, and cancels its pending reminders.
- If the most recent reminder scheduling attempt failed, shows "Saved, but reminder could not be scheduled" with a Retry action.

### Settings

- **Base currency:** searchable ISO 4217 picker. Changing it shows a confirmation explaining that existing amounts keep their numeric values and are re-labeled into the new currency; nothing is converted. Confirming updates all subscriptions and resyncs reminder content.
- **Default reminder lead time:** 0 to 60 days, default 3. Applies to new subscriptions only; existing subscriptions keep their own value.
- **Theme:** system, light, dark.
- **Notifications:** shows platform capability and permission status. Includes a "Show details in notifications" toggle (default on); when off, notifications use generic text without subscription name, price, or date. Provides a shortcut to system settings when permission is denied and a manual "Retry reminders" action.
- **Privacy & about:** plain-language privacy summary, app version, local-only/no-backup disclosure, and a platform note explaining where scheduled reminders are and are not available. Also states that data is protected by the OS app sandbox and device encryption, with no app-level encryption or app lock in Milestone 1.

## 3. Technical Architecture

### Stack

- **Flutter stable** with bundled Dart, installed from scratch via Homebrew.
- **State and dependency injection:** `flutter_riverpod`.
- **Navigation:** `go_router`.
- **Local persistence:** `drift` with `drift_flutter`; code generation via `drift_dev` and `build_runner`.
- **Notifications:** `flutter_local_notifications` with `timezone` and `flutter_timezone`.
- **Formatting:** `intl`.
- **Identifiers:** `uuid` (UUID v4).
- **Linting:** `flutter_lints`.
- **Testing:** `flutter_test`, `integration_test`, and Drift's in-memory `NativeDatabase.memory()` for data tests.

No analytics, tracking, crash-reporting, or advertising SDKs are included. The app makes no network requests in Milestone 1.

### Module structure

```text
lib/
  app/
    bootstrap.dart
    router.dart
    theme.dart
  core/
    database/
      app_database.dart
      tables.dart
      daos/
    notifications/
      notification_gateway.dart
      local_notification_gateway.dart
      reminder_scheduler.dart
      reminder_sync_status.dart
    formatting/
    errors/
  features/
    onboarding/
      domain/
      data/
      presentation/
    dashboard/
      domain/
      data/
      presentation/
    subscriptions/
      domain/
        subscription.dart
        billing_cycle.dart
        renewal_calculator.dart
        subscription_repository.dart
        subscription_totals.dart
      data/
        drift_subscription_repository.dart
      presentation/
        subscriptions_list_screen.dart
        subscription_detail_screen.dart
        subscription_form_screen.dart
        controllers/
        widgets/
    settings/
      domain/
      data/
      presentation/
```

### Boundaries and dependency direction

- **Presentation** depends on domain interfaces and Riverpod controllers. It never talks to Drift or the notification plugin directly.
- **Application controllers** (`AsyncNotifier` and `StreamProvider`) coordinate use cases, call repositories, and trigger reminder synchronization.
- **Domain** contains immutable entities, `RenewalCalculator`, total calculations, validation rules, and repository interfaces. It has no Flutter plugin dependencies.
- **Data** implements domain interfaces using Drift DAOs and maps database rows to domain entities.
- **Core** owns the database schema, notification gateway interface and implementation, formatting helpers, and shared failure types.
- **App** composes dependencies in `ProviderScope`, configures the router, and applies the theme.

### Routing

- `go_router` with a shell route for Home, Subscriptions, and Settings.
- Add, edit, and detail routes are pushed outside the shell as full-screen pages.
- Deep links and browser back navigation work on web.

### State and error model

- Screens watch Drift-backed `StreamProvider`s through Riverpod, so list and total views update reactively after writes.
- Commands use `AsyncNotifier` subclasses that expose loading, data, and error states.
- Domain failures are represented explicitly (validation, storage, notification, unsupported platform) and mapped to user-facing messages at the presentation boundary. Unexpected exceptions are caught at controller boundaries and shown as recoverable errors.
- Tests override providers with in-memory repositories and a fake notification gateway.

### Storage

- One Drift database stores subscriptions and app settings.
- All money is stored as integer minor units. Currency decimal digits determine validation and formatting.
- Dates are stored as ISO `YYYY-MM-DD` strings representing local calendar dates.
- The database schema starts at version 1 with Drift migrations configured from the beginning.

Drift supports all six targets. Web requires `sqlite3.wasm` and `drift_worker.js` to be added to `web/` during setup.

Local data is protected by the OS app sandbox and device encryption. Milestone 1 does not add SQLCipher encryption or a biometric/PIN app lock.

## 4. Data Model and Rules

### `subscriptions` table

| Column | Type | Constraints / notes |
| --- | --- | --- |
| `id` | TEXT | Primary key; UUID v4 string |
| `name` | TEXT | Not null; trimmed non-empty |
| `price_minor` | INTEGER | Not null; `>= 0` |
| `cycle_count` | INTEGER | Not null; `>= 1` |
| `cycle_unit` | TEXT | Not null; one of `day`, `week`, `month`, `year` |
| `anchor_date` | TEXT | Not null; ISO local date |
| `next_renewal_date` | TEXT | Nullable; ISO local date; indexed; null only when status is canceled |
| `category` | TEXT | Nullable; trimmed/collapsed free text, compared case-insensitively |
| `reminder_enabled` | INTEGER | Not null; boolean; defaults to 1 |
| `reminder_days_before` | INTEGER | Not null; 0–60; defaults to 3 |
| `status` | TEXT | Not null; `active`, `paused`, or `canceled`; indexed |
| `notes` | TEXT | Nullable |
| `notification_id` | INTEGER | Not null; unique base notification ID; random integer in 1–2,000,000 generated at creation |
| `created_at` | INTEGER | Not null; UTC epoch milliseconds |
| `updated_at` | INTEGER | Not null; UTC epoch milliseconds |

### `app_settings` table

Single row with `id = 1`.

| Column | Type | Constraints / notes |
| --- | --- | --- |
| `id` | INTEGER | Primary key; fixed to 1 |
| `base_currency_code` | TEXT | Not null; ISO 4217 code |
| `default_reminder_days` | INTEGER | Not null; 0–60; default 3 |
| `theme_mode` | TEXT | Not null; `system`, `light`, or `dark` |
| `onboarding_complete` | INTEGER | Not null; boolean; default 0 |
| `show_notification_details` | INTEGER | Not null; boolean; default 1 |
| `notification_rationale_shown` | INTEGER | Not null; boolean; default 0; persists the one automatic permission attempt |

### Billing cycle representation

- Presets map to `cycle_count` and `cycle_unit`:
  - Weekly → 1 week
  - Monthly → 1 month
  - Quarterly → 3 months
  - Every 6 months → 6 months
  - Yearly → 1 year
- Custom cycles allow `cycle_unit` of `day`, `week`, or `month` with `cycle_count >= 1`.
- `year` exists in the storage model for yearly presets and future use.

### Renewal date calculation

`RenewalCalculator` is a pure domain module and the single source of truth for dates.

- All date math operates on local calendar dates, never UTC timestamps.
- Day and week cycles advance by exact calendar days (`cycle_count` or `cycle_count * 7`).
- Month cycles advance by `cycle_count` calendar months, preserving the anchor day and clamping to the last day of the target month. Example: anchor Jan 31 produces Feb 28 (or Feb 29 in a leap year), then Mar 31, then Apr 30.
- Year cycles advance by `cycle_count` calendar years, preserving the anchor month and day and clamping Feb 29 to Feb 28 in non-leap years.
- `anchorDate` is the schedule origin. It is re-anchored whenever the billing cycle or next renewal date is edited, and when a canceled subscription is reactivated with a new next renewal date.
- Normalization applies to active and paused subscriptions. Paused subscriptions keep their schedule advancing. Canceled subscriptions have no next renewal date and are skipped.
- To normalize, the calculator finds the smallest occurrence at or after today based on `anchorDate` and the current cycle. If a renewal falls today, it stays today; only dates strictly before today advance.
- `nextRenewalDate` is persisted for sorting, reminder scheduling, and UI queries. It is recomputed on app start, app resume, and after every subscription write.

### Totals

- Only `active` subscriptions contribute to monthly and yearly totals.
- **Monthly equivalent** and **yearly equivalent** are derived from `priceMinor` and the cycle:
  - Day cycle: yearly = price × 365.25 ÷ cycleCountInDays; monthly = yearly ÷ 12.
  - Week cycle: yearly = price × 52 ÷ cycleCountInWeeks; monthly = yearly ÷ 12.
  - Month cycle: yearly = price × 12 ÷ cycleCountInMonths; monthly = price ÷ cycleCountInMonths (equivalent to yearly ÷ 12).
  - Year cycle: yearly = price ÷ cycleCountInYears; monthly = yearly ÷ 12.
- Intermediate calculations use exact rational/integer arithmetic. Rounding to the currency's display precision happens only at the final display step.
- Zero-price subscriptions are allowed and contribute zero.

### Currency

- All subscriptions use `AppSettings.baseCurrencyCode`.
- Changing the base currency requires explicit confirmation that existing numeric amounts are not converted and will be re-labeled into the new currency. All subscriptions update at once, and reminder content is resynced.
- Price validation and display decimal places follow the selected currency's minor-unit precision.

### Data flow

1. UI reads subscriptions and settings through Riverpod providers backed by Drift streams.
2. Add/edit/delete/pause/resume commands validate input, then call the subscription repository.
3. The repository writes in a Drift transaction, updating `updatedAt`, applying status rules (paused keeps its schedule; canceled clears next renewal), and normalizing `nextRenewalDate`.
4. After a successful commit, the controller invokes `ReminderScheduler.sync()`.
5. Reminder sync cancels stale notifications and schedules the rolling 12-month horizon for eligible active subscriptions.
6. Settings changes apply immediately. Reminder-default changes affect new subscriptions only. A confirmed base-currency change re-labels all stored prices and resyncs reminder content; changing notification detail visibility also resyncs reminders.
7. Deleting a subscription removes its row and cancels its pending reminders.

## 5. Reminders

### Notification gateway

`NotificationGateway` is an interface with a `flutter_local_notifications` implementation. It exposes:

- Platform capability for background-scheduled reminders.
- Permission status and a permission request method.
- Schedule, cancel, cancel-all, and list-pending operations.
- A safe failure result that never throws through repository writes.

A fake gateway is used in tests. Feature code never imports the plugin directly.

### Timing

- Reminder fire time is **09:00 local time** on `nextRenewalDate - reminderDaysBefore`.
- If the computed fire time for the current cycle is already in the past while the renewal date is still today or later, do not fire a late notification. The subscription shows the **Due soon** badge in-app instead. Later cycles schedule normally.
- By default, the notification body identifies the subscription, formatted price, renewal date, and whether it renews today or in N days. When "Show details in notifications" is off, notifications use a generic title and body ("Upcoming subscription renewal" / "You have a subscription renewing soon.") with no name, price, or date.
- Notification titles and bodies use the base currency formatting rules.

### Permission flow

- Notification permission is never requested on cold launch or during onboarding.
- Automatic prompt: while the OS permission status is undetermined and `notification_rationale_shown` is false, saving a reminder-enabled subscription (or enabling reminders on an existing one) shows a short rationale, then requests system permission. Showing the rationale is persisted before the system prompt. After this first attempt, the app never auto-prompts again, whether permission was allowed, denied, or dismissed.
- On platforms with no background scheduling (Windows, Linux, web), the app skips the system permission request and shows a platform note that reminders appear in-app while the app is open.
- If permission is denied, the subscription still saves and works normally. The app shows a non-blocking notice, and Settings displays the denied status, explains that in-app upcoming renewals remain available, and offers a shortcut to system settings where supported.
- A manual "Retry reminders" action in Settings resynchronizes pending notifications. If OS permission is still undetermined, it may request permission from Settings after showing the rationale.
- Changing the notification detail toggle resynchronizes notifications.

### Platform behavior

| Platform | Background-scheduled reminder | Behavior |
| --- | --- | --- |
| Android | Yes | Schedule rolling horizon up to 300 occurrences; resync on app start/resume and data changes |
| iOS | Yes | Schedule the soonest 64 occurrences globally; remaining eligible subscriptions show due-soon in-app |
| macOS | Yes | Schedule rolling horizon up to 300 occurrences |
| Windows | No | In-app due/upcoming reminders while the app is open |
| Linux | No | In-app due/upcoming reminders while the app is open |
| Web | No | In-app due/upcoming reminders while the app is open |

On Windows, Linux, and web, the guaranteed reminder experience is the in-app due/upcoming indicator. The gateway may additionally show an immediate notification while the app is running only if the platform supports it without an extra permission flow; this is best-effort and never replaces the in-app indicator.

### Scheduling rules

- For each active subscription with reminders enabled, generate all reminder occurrences whose fire time is in the next 12 months and not already in the past. Sort occurrences globally by fire time.
- Schedule occurrences in order up to the platform-safe cap: iOS 64, Android 300, macOS 300. Unscheduled eligible subscriptions still show Due soon in-app.
- Use per-occurrence notification IDs derived as `notification_id × 1000 + slot`, where `slot` is 0–999 for a subscription's ordered upcoming occurrences. This keeps IDs unique and within the 32-bit signed range.
- On each sync, cancel all pending renewal notifications owned by the app and schedule the current horizon, so rescheduling replaces stale occurrences without duplicates.
- Cancel pending reminders when a subscription is paused, canceled, deleted, or has reminders disabled.
- Reschedule when a subscription is created, reactivated, or has its cycle, next renewal date, reminder settings, base currency, or notification detail setting changed; when permission is granted; or when a manual retry runs.
- Resync on app start, app resume, and after detecting a local date or timezone change. Initialize the timezone database before any scheduling call.
- On Android, use inexact alarm mode for day-level reminders to avoid requesting the restricted exact-alarm permission, and configure the plugin's receivers for rescheduling after device reboot.
- Reminder scheduling failures never roll back subscription saves. The error is kept in in-memory sync status, surfaced as "Saved, but reminder could not be scheduled," and retried on the next sync or manual retry.

## 6. Error Handling and Validation

### Input validation

- Name: trimmed, non-empty, with a reasonable maximum length of 100 characters.
- Price: required, zero or positive, no more fractional digits than the base currency supports, and within a safe integer range for minor units.
- Cycle count: integer, at least 1, with a maximum of 10,000 to keep date arithmetic bounded.
- Next renewal date: required, valid local date, today or later.
- Reminder lead time: integer from 0 to 60.
- Status and cycle unit: must match allowed enum values.
- Notes: optional, maximum 1,000 characters.

Validation runs in the domain layer and again in the form. Errors appear inline next to fields; invalid forms do not call repositories.

### Storage failures

- All multi-step writes run in a Drift transaction and roll back on failure.
- A failed save shows an actionable message and leaves the form populated so the user does not lose input.
- A failed delete leaves the subscription intact and shows an error.
- If browser storage is unavailable or blocked, show a blocking explanation with a Retry action and never fall back to session-only or other volatile storage.
- Database initialization or migration failure shows a blocking recovery screen with a Retry action and a short diagnostic message instead of a blank screen.

### Notification failures

- Scheduling failures are non-blocking and stored in in-memory reminder sync status.
- They are shown on the affected detail screen and in Settings, with a Retry action.
- A later successful sync clears the error.

### Date and timezone safety

- Renewal dates are local calendar dates and never converted to UTC timestamps.
- The local timezone database is initialized before scheduling and formatting uses the device's current timezone.
- On resume, the app recomputes normalized renewal dates for active and paused subscriptions and resyncs reminders so a travel-related timezone change does not leave stale notifications.

## 7. Testing Strategy

### Unit tests

- `RenewalCalculator`:
  - Weekly, monthly, quarterly, every 6 months, yearly, and custom day/week/month cycles.
  - Month-end clamping (Jan 31 → Feb 28/29 → Mar 31 → Apr 30).
  - Leap-year handling for Feb 29 monthly and yearly schedules.
  - Normalization from a past anchor, a renewal today, and a future renewal.
  - Cycle counts greater than 1.
  - Re-anchoring when either the cycle or next renewal date is edited.
  - Paused subscriptions keep advancing; canceled subscriptions have no next renewal and require a new date on reactivation.
- Totals:
  - Monthly and yearly equivalents for each cycle type.
  - Custom day and week cycles.
  - Mixed cycles summed with deterministic final rounding.
  - Active-only inclusion; paused and canceled excluded; zero-price included.
- Validation:
  - Name, price precision, cycle bounds, date bounds, reminder bounds, notes length.
  - Strict locale price parsing: strips spaces and currency symbols, accepts at most one locale decimal separator, rejects thousands grouping and excess precision.
  - Category normalization and case-insensitive grouping.
- Formatters and currency picker behavior using representative zero-decimal, two-decimal, and three-decimal currencies.

### Data tests

- Drift DAO and repository tests using `NativeDatabase.memory()`:
  - Create, read, update, delete.
  - Transaction rollback on failure.
  - Status transitions, nullable next renewal for canceled records, and reminder field persistence.
  - Base currency changes re-label existing amounts without changing numeric values and trigger reminder resync.
  - Notification detail visibility and rationale-shown settings persist with correct defaults.
  - Category labels are trimmed and whitespace-collapsed; case variants group together.
  - Default reminder days applied to new subscriptions only.
  - Schema version 1 creation and migration test harness.

### State tests

- Riverpod controller tests with fake repositories and a fake notification gateway:
  - Save → repository write → reminder sync ordering.
  - Notification failure does not fail the save and sets sync status.
  - Reminder horizon generation, global soonest-first scheduling, platform caps, stale-notification cancellation, and per-occurrence notification IDs.
  - Pause/cancel/delete cancel reminders; resume/reactivate with a new date schedules them.
  - Permission auto-prompt occurs at most once; denial does not repeat the prompt.
  - Retry clears a previous sync error on success.
  - Settings changes do not overwrite existing subscriptions' reminder lead times; base-currency and notification-detail changes resync reminders.

### Widget tests

- Onboarding currency selection and completion.
- Home totals, upcoming list, empty states, and due-soon badge.
- Subscriptions search, merged category filters, status filters, sort, and no-results state.
- Add/edit validation messages, including strict locale price parsing, and successful submit.
- Detail actions with confirmation for cancel/delete.
- Settings base-currency no-conversion confirmation, notification detail toggle, and reminder states.
- Permission-denied and unsupported-platform messaging.
- Web storage-unavailable blocking state with Retry.
- No-backup disclosure in onboarding and Settings.
- Accessibility labels and semantics for interactive controls.

### Integration tests

- Add a subscription, verify it appears on Home and in the subscriptions list, empty form validation, and (where the test harness supports restart) persistence across app restart.
- Notification gateway contract tests on available platforms; platform-specific scheduling verified manually on simulators/devices where automated assertions are not practical.

### Build and quality gates

- `flutter analyze` with `flutter_lints` passes.
- `flutter test` passes.
- Local builds succeed for:
  - Web (`flutter build web`)
  - macOS (`flutter build macos`)
  - iOS without signing (`flutter build ios --no-codesign`)
  - Android (`flutter build apk --debug` or equivalent)
- The Milestone 1 launch gate is the Apple App Store, Google Play, and web. macOS is built and verified locally. Windows and Linux builds are verified through a GitHub Actions CI matrix; desktop store submissions follow after Milestone 1.
- GitHub Actions CI runs on pushes and pull requests in the private `shakibdshy/subs-list` repository: static analysis and tests on Ubuntu, plus build checks for web and Android on Ubuntu, macOS and iOS without signing on macOS, Windows on Windows, and Linux on Ubuntu.

## 8. Toolchain Setup and Delivery

### From-scratch macOS setup

1. Install Flutter stable via Homebrew (`brew install --cask flutter`); Dart is bundled.
2. Run `flutter doctor` and accept Xcode licenses. Install CocoaPods if `flutter doctor` reports it missing.
3. Install Android Studio and the Android SDK, accept SDK licenses, and create an Android emulator.
4. Verify Chrome is available for web debugging.
5. Enable macOS and desktop support in Flutter configuration.
6. Add Drift's `sqlite3.wasm` and `drift_worker.js` to `web/`.
7. Create the Flutter project at `Products/subs_list` with project name `subs_list`.
8. Configure the Android `applicationId`, iOS/macOS bundle identifiers, and Windows identity to `com.subslist.app`.
9. Initialize git in the project root and push it to the private GitHub repository `shakibdshy/subs-list`.
10. Add GitHub Actions CI for analysis, tests, and cross-platform builds.

### Release readiness

- Material 3 light/dark themes, app icon, splash screen, responsive layouts, and accessibility checks (semantics, contrast, text scaling, touch targets).
- English UI copy structured for future localization.
- Privacy policy and in-app privacy summary stating:
  - Subscription data is stored locally on the device.
  - Data is not backed up in Milestone 1; uninstalling the app or clearing browser storage deletes it.
  - No analytics, tracking, or advertising SDKs are used.
  - No network calls are made in Milestone 1.
  - Notifications are scheduled locally.
  - Local data relies on the OS app sandbox and device encryption; there is no app-level encryption or biometric lock.
- A no-backup disclosure appears in onboarding, Settings, and store listing copy.
- Android notification permission configuration and iOS/macOS notification setup.
- Web deployment uses Cloudflare Pages via Wrangler, with SPA fallback for deep links (including `/privacy`), using the `*.pages.dev` hostname until a custom domain is chosen.
- Milestone 1 is store-ready, not submission-gated: signed-build configuration, metadata drafts, privacy policy, and a submission checklist are in scope. Apple and Google account enrollment, signing credentials, and actual store submission are manual follow-ups outside implementation.

### Suggested implementation order

1. Toolchain installation and project scaffold.
2. Database schema, domain entities, `RenewalCalculator`, and repository.
3. Subscription list, add/edit, and detail screens.
4. Home totals and upcoming renewals.
5. Onboarding and settings.
6. Reminder gateway, scheduler, permission flow, and resync triggers.
7. Platform configuration (Android/iOS/macOS/web assets), accessibility, visual polish.
8. Unit, data, state, widget, and integration tests; build verification.

### Later milestones

- **Milestone 2:** spending analytics, multi-currency, and manual JSON export/import.
- **Milestone 3:** cloud accounts, cross-device sync, and household sharing.
- **Milestone 4:** email/bank/CSV import, bulk export, and background reminders on Windows/Linux/web.
