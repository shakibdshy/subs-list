enum ReminderPlatform {
  android,
  ios,
  macOS,
  unsupported;

  bool get supportsScheduledReminders => this != ReminderPlatform.unsupported;

  int get maxScheduledReminders => switch (this) {
    ReminderPlatform.android => 300,
    ReminderPlatform.ios => 64,
    ReminderPlatform.macOS => 300,
    ReminderPlatform.unsupported => 0,
  };
}

enum NotificationPermissionStatus { undetermined, granted, denied }

class ScheduledNotification {
  const ScheduledNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
}

class NotificationOperationResult {
  const NotificationOperationResult.success() : errorMessage = null;

  const NotificationOperationResult.failure(String this.errorMessage);

  final String? errorMessage;

  bool get isSuccess => errorMessage == null;
}

abstract interface class NotificationGateway {
  ReminderPlatform get platform;

  Future<NotificationOperationResult> initialize();

  Future<NotificationPermissionStatus> permissionStatus();

  Future<NotificationPermissionStatus> requestPermission();

  Future<bool> openSystemSettings();

  Future<NotificationOperationResult> schedule(
    List<ScheduledNotification> notifications,
  );

  Future<NotificationOperationResult> cancel(int id);

  Future<NotificationOperationResult> cancelAll();

  Future<List<int>> pendingNotificationIds();
}
