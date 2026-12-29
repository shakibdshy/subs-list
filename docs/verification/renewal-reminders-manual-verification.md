# Renewal Reminders Manual Verification

Date: 2026-12-25

## Automated contract and platform checks

| Area | Evidence | Result |
| --- | --- | --- |
| Gateway contract (initialize, permission status, schedule, pending list, single cancel, pending-only cancel-all) | `test/core/notifications/local_notification_gateway_test.dart`, `test/core/notifications/reminder_sync_test.dart` | Pass |
| Permission single-attempt flow, rationale dismissal, denial, manual retry, single-flight requests | `test/core/notifications/reminder_permission_flow_test.dart`, `test/features/reminders/reminder_flow_test.dart` | Pass |
| Horizon generation, 09:00 fire time, global sort, caps (iOS 64, Android/macOS 300), IDs, stale replacement | `test/core/notifications/reminder_scheduler_test.dart`, `test/core/notifications/reminder_sync_test.dart` | Pass |
| Android inexact alarm mode, no exact-alarm permission, boot receivers | `test/platform/notification_platform_config_test.dart` | Pass |
| Timezone refresh before scheduling | `test/core/notifications/local_notification_gateway_test.dart` | Pass |
| Start/resume, local date, and timezone change resync | `test/features/reminders/reminder_flow_test.dart` | Pass |
| Windows/Linux/web in-app fallback and no permission prompt | `test/core/notifications/reminder_permission_flow_test.dart`, `test/features/reminders/reminder_flow_test.dart`, `test/platform/notification_platform_config_test.dart` (Windows/Linux platform mapping; web fallback uses the same unsupported path via the `kIsWeb` guard) | Pass |
| Real plugin scheduling on available targets | `flutter test integration_test/local_notification_gateway_test.dart -d macos` and `-d emulator-5554` | Pass (initialize, permission status read, schedule pending, list pending, cancel one, cancel all pending) |

## Real-device and emulator verification

- **Android emulator (API 36, kairos-api36)** — real plugin scheduled an
  inexact alarm for `com.subslist.app` (`window=+1h`, no exact-alarm permission,
  `ScheduledNotificationReceiver`). After `adb reboot`, the plugin's
  `ScheduledNotificationBootReceiver` rescheduled the same alarm at the same
  original trigger time. Verified 2026-12-25.
- **macOS desktop** — real plugin integration smoke test initialized timezone
  data and the plugin, read permission status, scheduled a notification, listed
  it as pending, cancelled it individually, and cancelled all pending
  notifications. Verified 2026-12-25.
- **Web/Chrome** — in-app reminder fallback (Due Soon indicator on Home and
  Subscriptions) and the Settings in-app reminder note verified in the real
  web release build during browser visual QA on 2026-12-25.

## Manual interactive checklist

These remaining checks require physical interaction with the OS permission UI
and should be repeated during the final store smoke test:

- [ ] Permission allow dialog: save a reminder-enabled Subscription, continue on
  the rationale, allow notifications, confirm scheduled reminder in Settings.
- [ ] Permission deny dialog: deny the system prompt, confirm the Subscription
  saves, the non-blocking notice appears, Settings shows denied status and the
  system settings shortcut opens notification settings.
- [ ] Permission dismiss: dismiss the rationale, confirm no system prompt appears
  and a later manual "Retry reminders" can still request permission.
- [ ] Actual banner delivery: set a renewal/lead time that fires soon and
  confirm detailed vs generic notification content on screen.
- [ ] Device timezone travel: change device timezone while reminders are pending,
  resume the app, and confirm pending reminders reflect the new local 09:00.
- [x] Android reboot: alarm survived reboot and was rescheduled by the plugin
  boot receiver (verified on emulator).
- [x] Real pending scheduling/cancellation on Android emulator and macOS.
