import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

abstract interface class NotificationPluginAdapter {
  Future<bool?> initialize({required InitializationSettings settings});

  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >();

  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
  });

  Future<void> cancel({required int id});

  Future<void> cancelAllPendingNotifications();

  Future<List<PendingNotificationRequest>> pendingNotificationRequests();
}

class FlutterLocalNotificationsPluginAdapter
    implements NotificationPluginAdapter {
  FlutterLocalNotificationsPluginAdapter(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<bool?> initialize({required InitializationSettings settings}) {
    return _plugin.initialize(settings: settings);
  }

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() {
    return _plugin.resolvePlatformSpecificImplementation<T>();
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      scheduledDate: scheduledDate,
      notificationDetails: notificationDetails,
      androidScheduleMode: androidScheduleMode,
      title: title,
      body: body,
    );
  }

  @override
  Future<void> cancel({required int id}) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAllPendingNotifications() =>
      _plugin.cancelAllPendingNotifications();

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() =>
      _plugin.pendingNotificationRequests();
}

class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway({
    NotificationPluginAdapter? adapter,
    this.wasPermissionRequested,
    Future<String> Function()? localTimezoneIdentifier,
    this.notificationsEnabled,
    this.requestPermissionResult,
    this.openSystemSettingsResult,
  }) : _plugin =
           adapter ??
           FlutterLocalNotificationsPluginAdapter(
             FlutterLocalNotificationsPlugin(),
           ),
       localTimezoneIdentifier =
           localTimezoneIdentifier ?? _platformLocalTimezone;

  static const _channelId = 'renewal_reminders';
  static const _channelName = 'Renewal Reminders';
  static const _channelDescription = 'Upcoming subscription renewals';
  static const androidScheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;

  final NotificationPluginAdapter _plugin;
  final Future<bool> Function()? wasPermissionRequested;
  final Future<String> Function() localTimezoneIdentifier;
  final Future<bool?> Function()? notificationsEnabled;
  final Future<bool?> Function()? requestPermissionResult;
  final Future<bool> Function()? openSystemSettingsResult;
  bool _timeZonesInitialized = false;
  bool _pluginInitialized = false;
  bool _requestedInSession = false;
  Future<NotificationOperationResult>? _inFlightInitialize;
  Future<NotificationPermissionStatus>? _inFlightPermissionRequest;

  static Future<String> _platformLocalTimezone() async {
    return (await FlutterTimezone.getLocalTimezone()).identifier;
  }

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
  Future<NotificationOperationResult> initialize() {
    if (!platform.supportsScheduledReminders) {
      return Future.value(const NotificationOperationResult.success());
    }
    final inFlight = _inFlightInitialize;
    if (inFlight != null) return inFlight;

    final future = _performInitialize();
    _inFlightInitialize = future;
    future.then<void>(
      (_) {
        if (identical(_inFlightInitialize, future)) {
          _inFlightInitialize = null;
        }
      },
      onError: (_, _) {
        if (identical(_inFlightInitialize, future)) {
          _inFlightInitialize = null;
        }
      },
    );
    return future;
  }

  Future<NotificationOperationResult> _performInitialize() async {
    try {
      if (!_pluginInitialized) {
        const darwinSettings = DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          requestProvisionalPermission: false,
          requestCriticalPermission: false,
        );
        final initialized = await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_stat_renewal'),
            iOS: darwinSettings,
            macOS: darwinSettings,
          ),
        );
        // Darwin initialization returns false when no permission was requested;
        // that is expected because permissions are requested contextually.
        if (platform == ReminderPlatform.android && initialized == false) {
          return const NotificationOperationResult.failure(
            'Notification plugin initialization failed.',
          );
        }
        _pluginInitialized = true;
      }
      return const NotificationOperationResult.success();
    } catch (error) {
      return NotificationOperationResult.failure(error.toString());
    }
  }

  Future<tz.Location> _resolveTimezone() async {
    if (!_timeZonesInitialized) {
      tz_data.initializeTimeZones();
      _timeZonesInitialized = true;
    }
    final identifier = await localTimezoneIdentifier();
    final location = tz.getLocation(identifier);
    tz.setLocalLocation(location);
    return location;
  }

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    if (!platform.supportsScheduledReminders) {
      return NotificationPermissionStatus.undetermined;
    }

    final initialized = await initialize();
    if (!initialized.isSuccess) {
      throw StateError(
        initialized.errorMessage ?? 'Notification plugin initialization failed.',
      );
    }

    bool? enabled;
    if (notificationsEnabled != null) {
      enabled = await notificationsEnabled!();
    } else {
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
    }

    if (enabled == true) return NotificationPermissionStatus.granted;
    if (_requestedInSession) return NotificationPermissionStatus.denied;
    final requestAttempted = await wasPermissionRequested?.call() ?? false;
    return requestAttempted
        ? NotificationPermissionStatus.denied
        : NotificationPermissionStatus.undetermined;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() {
    if (!platform.supportsScheduledReminders) {
      return Future.value(NotificationPermissionStatus.undetermined);
    }
    final inFlight = _inFlightPermissionRequest;
    if (inFlight != null) return inFlight;

    final future = _performRequestPermission();
    _inFlightPermissionRequest = future;
    future.then<void>(
      (_) {
        if (identical(_inFlightPermissionRequest, future)) {
          _inFlightPermissionRequest = null;
        }
      },
      onError: (_, _) {
        if (identical(_inFlightPermissionRequest, future)) {
          _inFlightPermissionRequest = null;
        }
      },
    );
    return future;
  }

  Future<NotificationPermissionStatus> _performRequestPermission() async {
    final initialized = await initialize();
    if (!initialized.isSuccess) {
      throw StateError(
        initialized.errorMessage ?? 'Notification plugin initialization failed.',
      );
    }

    bool? granted;
    if (requestPermissionResult != null) {
      granted = await requestPermissionResult!();
    } else {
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
    }

    if (granted == null) {
      throw StateError('Notification permission request did not complete.');
    }
    _requestedInSession = true;
    return granted
        ? NotificationPermissionStatus.granted
        : NotificationPermissionStatus.denied;
  }

  @override
  Future<bool> openSystemSettings() async {
    try {
      if (openSystemSettingsResult != null) {
        return await openSystemSettingsResult!();
      }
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
      final location = await _resolveTimezone();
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
          location,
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
          androidScheduleMode: androidScheduleMode,
        );
      }
      return const NotificationOperationResult.success();
    } catch (error) {
      return NotificationOperationResult.failure(error.toString());
    }
  }

  @override
  Future<NotificationOperationResult> cancel(int id) async {
    if (!platform.supportsScheduledReminders) {
      return const NotificationOperationResult.success();
    }

    final initResult = await initialize();
    if (!initResult.isSuccess) return initResult;

    try {
      await _plugin.cancel(id: id);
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
      await _plugin.cancelAllPendingNotifications();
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
