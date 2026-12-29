import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:subs_list/core/notifications/local_notification_gateway.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('schedules, lists, and cancels a real local notification', (
    tester,
  ) async {
    final gateway = LocalNotificationGateway();
    expect(gateway.platform.supportsScheduledReminders, isTrue);

    final initialized = await gateway.initialize();
    expect(initialized.isSuccess, isTrue, reason: initialized.errorMessage);

    final permission = await gateway.permissionStatus();
    expect(NotificationPermissionStatus.values, contains(permission));

    final scheduledAt = DateTime.now().add(const Duration(days: 1));
    final notifications = [
      ScheduledNotification(
        id: 1999001,
        title: 'Subs List verification',
        body: 'Real local notification scheduling works.',
        scheduledAt: scheduledAt,
      ),
    ];
    final scheduled = await gateway.schedule(notifications);
    expect(scheduled.isSuccess, isTrue, reason: scheduled.errorMessage);
    expect(await gateway.pendingNotificationIds(), contains(1999001));

    final cancelledOne = await gateway.cancel(1999001);
    expect(cancelledOne.isSuccess, isTrue, reason: cancelledOne.errorMessage);
    expect(await gateway.pendingNotificationIds(), isNot(contains(1999001)));

    expect(
      (await gateway.schedule(notifications)).isSuccess,
      isTrue,
    );
    final cancelled = await gateway.cancelAll();
    expect(cancelled.isSuccess, isTrue, reason: cancelled.errorMessage);
    expect(await gateway.pendingNotificationIds(), isNot(contains(1999001)));
  });
}
