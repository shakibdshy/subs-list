# Renewal Reminders Manual Verification

Date: 2026-12-25

## Automated contract and platform checks

| Area | Evidence | Result |
| --- | --- | --- |
| Gateway contract (initialize, permission status, schedule, pending list, single cancel, pending-only cancel-all) | `test/core/notifications/local_notification_gateway_test.dart`, `test/core/notifications/reminder_sync_test.dart` | Pass |
| Permission single-attempt flow, rationale dismissal, denial, manual retry | `test/core/notifications/reminder_permission_flow_test.dart`, `test/features/reminders/reminder_flow_test.dart` | Pass |
| Horizon generation, 09:00 fire time, global sort, caps (iOS 64, Android/macOS 300), IDs, stale replacement | `test/core/notifications/reminder_scheduler_test.dart`, `test/core/notifications/reminder_sync_test.dart` | Pass |
| Android inexact alarm mode, no exact-alarm permission, boot receivers | `test/platform/notification_platform_config_test.dart` | Pass |
| Timezone refresh before scheduling | `test/core/notifications/local_notification_gateway_test.dart` | Pass |
| Start/resume, local date, and timezone change resync | `test/features/reminders/reminder_flow_test.dart` | Pass |
| Windows/Linux/web in-app fallback and no permission prompt | `test/core/notifications/reminder_permission_flow_test.dart`, `test/features/reminders/reminder_flow_test.dart`, `test/platform/notification_platform_config_test.dart` | Pass |
| Real plugin scheduling on available desktop target (macOS) | `flutter test integration_test/local_notification_gateway_test.dart -d macos` | Pass (initialize, permission status read, schedule pending, list pending, cancel one, cancel all pending) |

## Manual device checklist

Use a supported device or simulator for the rows that require interactive OS UI
or device lifecycle events.

- [ ] Permission allow: save a reminder-enabled Subscription, continue on the
  rationale, allow notifications, confirm a reminder is scheduled in Settings.
- [ ] Permission deny: deny the system prompt, confirm the Subscription saves,
  the non-blocking notice appears, Settings shows denied status and the system
  settings shortcut opens notification settings.
- [ ] Permission dismiss: dismiss the rationale, confirm no system prompt
  appears and a later manual "Retry reminders" can still request permission.
- [ ] Scheduled delivery: set a Subscription renewal within the next day and a
  lead time that fires soon, confirm the notification uses detailed content, and
  repeat with "Show details in notifications" off to confirm generic content.
- [ ] Android reboot: schedule reminders on an Android device or emulator,
  reboot, confirm pending reminders are rescheduled and fire at 09:00 local.
- [ ] Timezone change: change device timezone while reminders are pending,
  resume the app, and confirm pending reminders reflect the new local 09:00.
- [ ] In-app fallback: open the web, Windows, or Linux build with a Due Soon
  Subscription, confirm Home shows the Due Soon/upcoming indicator and Settings
  shows the in-app reminder note without a permission prompt.

## Notes

- Milestone 1 was implemented on macOS with local macOS, iOS, Android, web,
  Windows, and Linux builds verified in CI. Interactive OS permission prompts,
  actual banner delivery, and Android reboot behavior require a physical device
  or manually driven simulator and should be checked before store submission.
- The macOS integration smoke test verified the real `flutter_local_notifications`
  adapter and timezone initialization end to end for scheduling, listing, and
  cancellation.
