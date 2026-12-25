class ReminderSyncStatus {
  const ReminderSyncStatus.idle()
    : failed = false,
      message = null;

  const ReminderSyncStatus.success()
    : failed = false,
      message = null;

  const ReminderSyncStatus.failure([
    this.message = defaultFailureMessage,
  ]) : failed = true;

  static const defaultFailureMessage =
      'Saved, but reminder could not be scheduled';

  final bool failed;
  final String? message;

  bool get hasError => failed;
}
