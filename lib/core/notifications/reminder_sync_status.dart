class ReminderSyncStatus {
  const ReminderSyncStatus.idle()
    : failed = false,
      message = null,
      subscriptionId = null;

  const ReminderSyncStatus.success()
    : failed = false,
      message = null,
      subscriptionId = null;

  const ReminderSyncStatus.failure({
    this.message = defaultFailureMessage,
    this.subscriptionId,
  }) : failed = true;

  static const defaultFailureMessage =
      'Saved, but reminder could not be scheduled';

  final bool failed;
  final String? message;
  final String? subscriptionId;

  bool get hasError => failed;

  bool affectsSubscription(String id) {
    return failed && (subscriptionId == null || subscriptionId == id);
  }
}
