import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway({
    FlutterLocalNotificationsPlugin? plugin,
    this.wasRationaleShown,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'renewal_reminders';
  static const _channelName = 'Renewal Reminders';
  static const _channelDescription = 'Upcoming subscription renewals';

  final FlutterLocalNotificationsPlugin _plugin;
  final Future<bool> Function()? wasRationaleShown;
  bool _initialized = false;
  bool _requestedInSession = false;

  @override
  ReminderPlatform get platform {
    if (kIsWeb) return ReminderPlatform.unsupported;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => ReminderPlatform.android,
      TargetPlatform.iOS => ReminderPlatform.ios,
      TargetPlatform.macOS => ReminderPlatform.macOS,
      _ => ReminderPlatform.unsupported,
    };
  }

  @override
  Future<NotificationOperationResult> initialize() async {
    if (_initialized) return const NotificationOperationResult.success();
    if (!platform.supportsScheduledReminders) {
      _initialized = true;
      return const NotificationOperationResult.success();
    }

    try {
      tz_data.initializeTimeZones();
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));

      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        requestProvisionalPermission: false,
        requestCriticalPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: darwinSettings,
          macOS: darwinSettings,
        ),
      );
      _initialized = true;
      return const NotificationOperationResult.success();
    } catch (error) {
      return NotificationOperationResult.failure(error.toString());
    }
  }

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    if (!platform.supportsScheduledReminders) {
      return NotificationPermissionStatus.undetermined;
    }

    try {
      await initialize();
      bool? enabled;
      switch (platform) {
        case ReminderPlatform.android:
          enabled = await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled();
        case ReminderPlatform.ios:
          enabled = (await _plugin
                  .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin
                  >()
                  ?.checkPermissions())
              ?.isEnabled;
        case ReminderPlatform.macOS:
          enabled = (await _plugin
                  .resolvePlatformSpecificImplementation<
                    MacOSFlutterLocalNotificationsPlugin
                  >()
                  ?.checkPermissions())
              ?.isEnabled;
        case ReminderPlatform.unsupported:
          return NotificationPermissionStatus.undetermined;
      }

      if (enabled == true) return NotificationPermissionStatus.granted;
      if (_requestedInSession) return NotificationPermissionStatus.denied;
      final rationaleShown = await wasRationaleShown?.call() ?? false;
      return rationaleShown
          ? NotificationPermissionStatus.denied
          : NotificationPermissionStatus.undetermined;
    } catch (_) {
      return NotificationPermissionStatus.undetermined;
    }
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    if (!platform.supportsScheduledReminders) {
      return NotificationPermissionStatus.undetermined;
    }

    try {
      await initialize();
      _requestedInSession = true;
      bool? granted;
      switch (platform) {
        case ReminderPlatform.android:
          granted = await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission();
        case ReminderPlatform.ios:
          granted = await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true);
        case ReminderPlatform.macOS:
          granted = await _plugin
              .resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true);
        case ReminderPlatform.unsupported:
          return NotificationPermissionStatus.undetermined;
      }
      return granted == true
          ? NotificationPermissionStatus.granted
          : NotificationPermissionStatus.denied;
    } catch (_) {
      _requestedInSession = true;
      return NotificationPermissionStatus.denied;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    try {
      bool? opened;
      switch (platform) {
        case ReminderPlatform.android:
          opened = await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.openAppNotificationSettings();
        case ReminderPlatform.ios:
          opened = await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.openAppNotificationSettings();
        case ReminderPlatform.macOS:
          opened = await _plugin
              .resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin
              >()
              ?.openAppNotificationSettings();
        case ReminderPlatform.unsupported:
          return false;
      }
      return opened ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<NotificationOperationResult> schedule(
    List<ScheduledNotification> notifications,
  ) async {
    if (!platform.supportsScheduledReminders) {
      return const NotificationOperationResult.success();
    }

    final initResult = await initialize();
    if (!initResult.isSuccess) return initResult;
    if (notifications.isEmpty) {
      return const NotificationOperationResult.success();
    }

    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      );

      for (final notification in notifications) {
        final local = notification.scheduledAt.toLocal();
        final scheduledDate = tz.TZDateTime(
          tz.local,
          local.year,
          local.month,
          local.day,
          local.hour,
          local.minute,
          local.second,
        );
        await _plugin.zonedSchedule(
          id: notification.id,
          title: notification.title,
          body: notification.body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      return const NotificationOperationResult.success();
    } catch (error) {
      return NotificationOperationResult.failure(error.toString());
    }
  }

  @override
  Future<NotificationOperationResult> cancelAll() async {
    if (!platform.supportsScheduledReminders) {
      return const NotificationOperationResult.success();
    }

    final initResult = await initialize();
    if (!initResult.isSuccess) return initResult;

    try {
      await _plugin.cancelAll();
      return const NotificationOperationResult.success();
    } catch (error) {
      return NotificationOperationResult.failure(error.toString());
    }
  }

  @override
  Future<List<int>> pendingNotificationIds() async {
    if (!platform.supportsScheduledReminders) return const [];
    final initResult = await initialize();
    if (!initResult.isSuccess) return const [];

    try {
      final pending = await _plugin.pendingNotificationRequests();
      return pending.map((notification) => notification.id).toList();
    } catch (_) {
      return const [];
    }
  }
}
