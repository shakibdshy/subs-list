import 'package:subs_list/core/notifications/notification_gateway.dart';

class FakeNotificationGateway implements NotificationGateway {
  FakeNotificationGateway({
    this.platform = ReminderPlatform.android,
    NotificationPermissionStatus initialPermission =
        NotificationPermissionStatus.granted,
    NotificationPermissionStatus? permissionAfterRequest,
    this.failInitialize = false,
    this.failPermissionStatus = false,
    this.failRequestPermission = false,
    this.failCancel = false,
    this.failSchedule = false,
    this.systemSettingsOpened = true,
  }) : permissionStatusValue = initialPermission,
       requestPermissionResult =
           permissionAfterRequest ??
           (initialPermission == NotificationPermissionStatus.denied
               ? NotificationPermissionStatus.denied
               : NotificationPermissionStatus.granted);

  @override
  final ReminderPlatform platform;

  NotificationPermissionStatus permissionStatusValue;
  NotificationPermissionStatus requestPermissionResult;
  bool failInitialize;
  bool failPermissionStatus;
  bool failRequestPermission;
  bool failCancel;
  bool failSchedule;
  bool systemSettingsOpened;

  int initializeCalls = 0;
  int permissionStatusCalls = 0;
  int requestPermissionCalls = 0;
  int scheduleCalls = 0;
  int cancelCalls = 0;
  int cancelAllCalls = 0;
  int openSystemSettingsCalls = 0;

  List<int> cancelledIds = [];
  List<ScheduledNotification> scheduled = [];
  List<int> pendingIds = [];
  List<String> events = [];
  Future<void> Function()? beforeRequestPermission;

  @override
  Future<NotificationOperationResult> initialize() async {
    initializeCalls++;
    return failInitialize
        ? const NotificationOperationResult.failure('initialize failed')
        : const NotificationOperationResult.success();
  }

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    permissionStatusCalls++;
    if (failPermissionStatus) {
      throw StateError('permission status failed');
    }
    return permissionStatusValue;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    requestPermissionCalls++;
    await beforeRequestPermission?.call();
    if (failRequestPermission) {
      throw StateError('permission request failed');
    }
    permissionStatusValue = requestPermissionResult;
    return requestPermissionResult;
  }

  @override
  Future<bool> openSystemSettings() async {
    openSystemSettingsCalls++;
    return systemSettingsOpened;
  }

  @override
  Future<NotificationOperationResult> schedule(
    List<ScheduledNotification> notifications,
  ) async {
    scheduleCalls++;
    events.add('schedule');
    if (failSchedule) {
      return const NotificationOperationResult.failure('schedule failed');
    }
    scheduled = List.of(notifications);
    pendingIds = notifications.map((notification) => notification.id).toList();
    return const NotificationOperationResult.success();
  }

  @override
  Future<NotificationOperationResult> cancel(int id) async {
    cancelCalls++;
    events.add('cancel');
    if (failCancel) {
      return const NotificationOperationResult.failure('cancel failed');
    }
    cancelledIds.add(id);
    pendingIds.remove(id);
    return const NotificationOperationResult.success();
  }

  @override
  Future<NotificationOperationResult> cancelAll() async {
    cancelAllCalls++;
    events.add('cancelAll');
    if (failCancel) {
      return const NotificationOperationResult.failure('cancel failed');
    }
    pendingIds = [];
    return const NotificationOperationResult.success();
  }

  @override
  Future<List<int>> pendingNotificationIds() async {
    return List.of(pendingIds);
  }
}
