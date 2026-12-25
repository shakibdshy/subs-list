import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/core/notifications/reminder_permission_flow.dart';
import 'package:subs_list/features/settings/data/drift_settings_repository.dart';

import '../../support/fake_notification_gateway.dart';

void main() {
  late AppDatabase database;
  late DriftSettingsRepository settingsRepository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    settingsRepository = DriftSettingsRepository(database);
    await settingsRepository.loadOrCreate(defaultBaseCurrencyCode: 'USD');
  });

  tearDown(() async {
    await database.close();
  });

  ReminderPermissionFlow flowFor(FakeNotificationGateway gateway) {
    return ReminderPermissionFlow(
      gateway: gateway,
      settingsRepository: settingsRepository,
      fallbackBaseCurrencyCode: 'USD',
    );
  }

  Future<bool> rationaleFlag() async {
    final settings = await settingsRepository.loadOrCreate(
      defaultBaseCurrencyCode: 'USD',
    );
    return settings.notificationRationaleShown;
  }

  test(
    'auto request persists the rationale flag before prompting, once only',
    () async {
      final gateway = FakeNotificationGateway(
        initialPermission: NotificationPermissionStatus.undetermined,
        permissionAfterRequest: NotificationPermissionStatus.granted,
      );
      bool? flagBeforeRequest;
      gateway.beforeRequestPermission = () async {
        flagBeforeRequest = await rationaleFlag();
      };
      final flow = flowFor(gateway);
      var rationaleCalls = 0;

      final result = await flow.maybeAutoRequest(
        showRationale: () async {
          rationaleCalls++;
          return true;
        },
      );

      expect(result, ReminderPermissionResult.granted);
      expect(rationaleCalls, 1);
      expect(flagBeforeRequest, isTrue);
      expect(await rationaleFlag(), isTrue);
      expect(gateway.requestPermissionCalls, 1);

      final second = await flow.maybeAutoRequest(
        showRationale: () async {
          rationaleCalls++;
          return true;
        },
      );

      expect(second, ReminderPermissionResult.alreadyDetermined);
      expect(rationaleCalls, 1);
      expect(gateway.requestPermissionCalls, 1);
    },
  );

  test('a denied system prompt is never auto-prompted again', () async {
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
      permissionAfterRequest: NotificationPermissionStatus.denied,
    );
    final flow = flowFor(gateway);
    var rationaleCalls = 0;

    final result = await flow.maybeAutoRequest(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );
    expect(result, ReminderPermissionResult.denied);
    expect(await rationaleFlag(), isTrue);

    final second = await flow.maybeAutoRequest(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );
    expect(second, ReminderPermissionResult.alreadyDetermined);
    expect(rationaleCalls, 1);
    expect(gateway.requestPermissionCalls, 1);
  });

  test('a dismissed rationale is still the single automatic attempt', () async {
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
    );
    final flow = flowFor(gateway);
    var rationaleCalls = 0;

    final result = await flow.maybeAutoRequest(
      showRationale: () async {
        rationaleCalls++;
        return false;
      },
    );

    expect(result, ReminderPermissionResult.dismissed);
    expect(await rationaleFlag(), isTrue);
    expect(gateway.requestPermissionCalls, 0);

    final second = await flow.maybeAutoRequest(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );
    expect(second, ReminderPermissionResult.alreadyAttempted);
    expect(rationaleCalls, 1);
    expect(gateway.requestPermissionCalls, 0);
  });

  test('does not prompt automatically when the rationale was already shown', () async {
    await settingsRepository.update(
      (current) => current.copyWith(notificationRationaleShown: true),
    );
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
    );
    final flow = flowFor(gateway);
    var rationaleCalls = 0;

    final result = await flow.maybeAutoRequest(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );

    expect(result, ReminderPermissionResult.alreadyAttempted);
    expect(rationaleCalls, 0);
    expect(gateway.requestPermissionCalls, 0);
  });

  test('does not prompt automatically when status is already determined', () async {
    for (final status in [
      NotificationPermissionStatus.granted,
      NotificationPermissionStatus.denied,
    ]) {
      final gateway = FakeNotificationGateway(initialPermission: status);
      final flow = flowFor(gateway);
      var rationaleCalls = 0;

      final result = await flow.maybeAutoRequest(
        showRationale: () async {
          rationaleCalls++;
          return true;
        },
      );

      expect(result, ReminderPermissionResult.alreadyDetermined);
      expect(rationaleCalls, 0);
      expect(gateway.requestPermissionCalls, 0);
    }
  });

  test('skips permission prompts when background scheduling is unsupported', () async {
    final gateway = FakeNotificationGateway(
      platform: ReminderPlatform.unsupported,
      initialPermission: NotificationPermissionStatus.undetermined,
    );
    final flow = flowFor(gateway);
    var rationaleCalls = 0;

    final result = await flow.maybeAutoRequest(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );

    expect(result, ReminderPermissionResult.notSupported);
    expect(rationaleCalls, 0);
    expect(gateway.permissionStatusCalls, 0);
    expect(gateway.requestPermissionCalls, 0);
  });

  test('manual retry may prompt only while status is undetermined', () async {
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
    );
    await settingsRepository.update(
      (current) => current.copyWith(notificationRationaleShown: true),
    );
    final flow = flowFor(gateway);
    var rationaleCalls = 0;

    final result = await flow.manualRequestIfUndetermined(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );

    expect(result, ReminderPermissionResult.granted);
    expect(rationaleCalls, 1);
    expect(gateway.requestPermissionCalls, 1);

    gateway.permissionStatusValue = NotificationPermissionStatus.denied;
    final denied = await flow.manualRequestIfUndetermined(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );
    expect(denied, ReminderPermissionResult.alreadyDetermined);
    expect(rationaleCalls, 1);
    expect(gateway.requestPermissionCalls, 1);

    gateway.permissionStatusValue = NotificationPermissionStatus.granted;
    final granted = await flow.manualRequestIfUndetermined(
      showRationale: () async {
        rationaleCalls++;
        return true;
      },
    );
    expect(granted, ReminderPermissionResult.alreadyDetermined);
    expect(gateway.requestPermissionCalls, 1);
  });

  test('manual retry persists the rationale flag before requesting', () async {
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
    );
    bool? flagBeforeRequest;
    gateway.beforeRequestPermission = () async {
      flagBeforeRequest = await rationaleFlag();
    };
    final flow = flowFor(gateway);

    final result = await flow.manualRequestIfUndetermined(
      showRationale: () async => true,
    );

    expect(result, ReminderPermissionResult.granted);
    expect(flagBeforeRequest, isTrue);
  });

  test('handles gateway failures safely', () async {
    final gateway = _ThrowingGateway();
    final flow = flowFor(FakeNotificationGateway());
    final throwingFlow = ReminderPermissionFlow(
      gateway: gateway,
      settingsRepository: settingsRepository,
      fallbackBaseCurrencyCode: 'USD',
    );

    expect(
      await flow.maybeAutoRequest(showRationale: () async => true),
      ReminderPermissionResult.alreadyDetermined,
    );
    expect(
      await throwingFlow.maybeAutoRequest(showRationale: () async => true),
      ReminderPermissionResult.denied,
    );
  });
}

class _ThrowingGateway implements NotificationGateway {
  @override
  ReminderPlatform get platform => ReminderPlatform.android;

  @override
  Future<NotificationOperationResult> initialize() async =>
      throw StateError('fail');

  @override
  Future<NotificationPermissionStatus> permissionStatus() async =>
      NotificationPermissionStatus.undetermined;

  @override
  Future<NotificationPermissionStatus> requestPermission() async =>
      throw StateError('fail');

  @override
  Future<bool> openSystemSettings() async => false;

  @override
  Future<NotificationOperationResult> schedule(
    List<ScheduledNotification> notifications,
  ) async => const NotificationOperationResult.failure('fail');

  @override
  Future<NotificationOperationResult> cancelAll() async =>
      const NotificationOperationResult.failure('fail');

  @override
  Future<List<int>> pendingNotificationIds() async => const [];
}
