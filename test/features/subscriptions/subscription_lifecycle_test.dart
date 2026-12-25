import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

void main() {
  late AppDatabase database;
  late DriftSubscriptionRepository repository;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 24, 12);
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftSubscriptionRepository(database, now: () => now);
  });

  tearDown(() async {
    await database.close();
  });

  test('update preserves anchor and next renewal when cycle and date are unchanged', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );
    now = DateTime(2027, 3, 10, 12);
    await repository.normalizeSchedules(today: DateTime(2027, 3, 10));

    final normalized = await repository.watchById(created.id).first;
    expect(normalized!.anchorDate, DateTime(2027, 1, 31));
    expect(normalized.nextRenewalDate, DateTime(2027, 3, 31));

    final updated = await repository.update(
      created.id,
      _draft(
        name: 'Netflix Premium',
        priceMinor: 1999,
        nextRenewalDate: DateTime(2027, 3, 31),
        category: 'Entertainment',
        notes: 'Shared plan',
      ),
    );

    expect(updated.name, 'Netflix Premium');
    expect(updated.priceMinor, 1999);
    expect(updated.category, 'Entertainment');
    expect(updated.notes, 'Shared plan');
    expect(updated.anchorDate, DateTime(2027, 1, 31));
    expect(updated.nextRenewalDate, DateTime(2027, 3, 31));
    expect(updated.createdAt, created.createdAt);
    expect(updated.notificationId, created.notificationId);
    expect(updated.updatedAt, now.toUtc());
  });

  test('update re-anchors at the displayed Next Renewal Date when the cycle changes', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );
    now = DateTime(2027, 3, 10, 12);
    await repository.normalizeSchedules(today: DateTime(2027, 3, 10));

    final updated = await repository.update(
      created.id,
      _draft(
        name: 'Netflix',
        billingCycle: BillingCycle.weekly,
        nextRenewalDate: DateTime(2027, 3, 31),
      ),
    );

    expect(updated.billingCycle.label, 'Weekly');
    expect(updated.anchorDate, DateTime(2027, 3, 31));
    expect(updated.nextRenewalDate, DateTime(2027, 3, 31));
  });

  test('update re-anchors when Next Renewal Date changes', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 15)),
    );

    final updated = await repository.update(
      created.id,
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 2, 20)),
    );

    expect(updated.anchorDate, DateTime(2027, 2, 20));
    expect(updated.nextRenewalDate, DateTime(2027, 2, 20));
  });

  test('editing to Canceled clears Next Renewal Date and reactivation requires a new date', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );

    final canceled = await repository.update(
      created.id,
      _draft(
        name: 'Netflix',
        nextRenewalDate: null,
        status: SubscriptionStatus.canceled,
      ),
    );
    expect(canceled.status, SubscriptionStatus.canceled);
    expect(canceled.nextRenewalDate, isNull);
    expect(canceled.anchorDate, DateTime(2027, 1, 31));

    await expectLater(
      repository.update(
        created.id,
        _draft(
          name: 'Netflix',
          nextRenewalDate: null,
          status: SubscriptionStatus.active,
        ),
      ),
      throwsArgumentError,
    );

    final reactivated = await repository.update(
      created.id,
      _draft(
        name: 'Netflix',
        nextRenewalDate: DateTime(2027, 4, 15),
        status: SubscriptionStatus.active,
      ),
    );
    expect(reactivated.status, SubscriptionStatus.active);
    expect(reactivated.anchorDate, DateTime(2027, 4, 15));
    expect(reactivated.nextRenewalDate, DateTime(2027, 4, 15));
  });

  test('Paused keeps its schedule advancing and Resume shows the next future renewal', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );

    final paused = await repository.pause(created.id);
    expect(paused.status, SubscriptionStatus.paused);
    expect(paused.nextRenewalDate, DateTime(2027, 1, 31));

    now = DateTime(2027, 4, 10, 12);
    await repository.normalizeSchedules(today: DateTime(2027, 4, 10));
    final advanced = await repository.watchById(created.id).first;
    expect(advanced!.status, SubscriptionStatus.paused);
    expect(advanced.anchorDate, DateTime(2027, 1, 31));
    expect(advanced.nextRenewalDate, DateTime(2027, 4, 30));

    final resumed = await repository.resume(created.id);
    expect(resumed.status, SubscriptionStatus.active);
    expect(resumed.nextRenewalDate, DateTime(2027, 4, 30));
  });

  test('Cancel clears Next Renewal Date and normalization skips Canceled rows', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );
    final paused = await repository.pause(created.id);
    expect(paused.status, SubscriptionStatus.paused);

    final canceled = await repository.cancel(created.id);
    expect(canceled.status, SubscriptionStatus.canceled);
    expect(canceled.nextRenewalDate, isNull);

    now = DateTime(2027, 6, 10, 12);
    await repository.normalizeSchedules(today: DateTime(2027, 6, 10));
    final afterNormalize = await repository.watchById(created.id).first;
    expect(afterNormalize!.status, SubscriptionStatus.canceled);
    expect(afterNormalize.nextRenewalDate, isNull);

    await expectLater(repository.pause(created.id), throwsStateError);
    await expectLater(repository.resume(created.id), throwsStateError);
  });

  test('delete permanently removes the Subscription', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );

    await repository.delete(created.id);

    expect(await repository.watchById(created.id).first, isNull);
    expect(await repository.watchSubscriptions().first, isEmpty);
  });

  test('normalizeSchedules updates Active and Paused dates without changing updatedAt', () async {
    final active = await repository.create(
      _draft(
        name: 'Active',
        nextRenewalDate: DateTime(2027, 1, 31),
      ),
    );
    final pausedSource = await repository.create(
      _draft(
        name: 'Paused',
        nextRenewalDate: DateTime(2027, 1, 31),
      ),
    );
    final paused = await repository.pause(pausedSource.id);
    expect(paused.updatedAt, now.toUtc());
    final originalActiveUpdatedAt = active.updatedAt;

    now = DateTime(2027, 4, 10, 12);
    await repository.normalizeSchedules(today: DateTime(2027, 4, 10));

    final activeAfter = await repository.watchById(active.id).first;
    final pausedAfter = await repository.watchById(paused.id).first;
    expect(activeAfter!.nextRenewalDate, DateTime(2027, 4, 30));
    expect(activeAfter.updatedAt, originalActiveUpdatedAt);
    expect(pausedAfter!.nextRenewalDate, DateTime(2027, 4, 30));
    expect(pausedAfter.updatedAt, paused.updatedAt);
  });

  test('invalid update leaves the existing Subscription intact', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );

    await expectLater(
      repository.update(
        created.id,
        _draft(
          name: 'a' * 101,
          nextRenewalDate: DateTime(2027, 2, 1),
        ),
      ),
      throwsArgumentError,
    );

    final reloaded = await repository.watchById(created.id).first;
    expect(reloaded!.name, 'Netflix');
    expect(reloaded.nextRenewalDate, DateTime(2027, 1, 31));
  });

  test('failed update rolls back and leaves the Subscription intact', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );
    await database.customStatement(
      "CREATE TRIGGER fail_subscription_update "
      "BEFORE UPDATE ON subscriptions "
      "BEGIN SELECT RAISE(ABORT, 'update failed'); END",
    );

    await expectLater(
      repository.update(
        created.id,
        _draft(
          name: 'Changed',
          nextRenewalDate: DateTime(2027, 2, 15),
        ),
      ),
      throwsA(anything),
    );

    final reloaded = await repository.watchById(created.id).first;
    expect(reloaded!.name, 'Netflix');
    expect(reloaded.anchorDate, DateTime(2027, 1, 31));
    expect(reloaded.nextRenewalDate, DateTime(2027, 1, 31));
  });

  test('failed delete leaves the Subscription intact', () async {
    final created = await repository.create(
      _draft(name: 'Netflix', nextRenewalDate: DateTime(2027, 1, 31)),
    );
    await database.customStatement(
      "CREATE TRIGGER fail_subscription_delete "
      "BEFORE DELETE ON subscriptions "
      "BEGIN SELECT RAISE(ABORT, 'delete failed'); END",
    );

    await expectLater(repository.delete(created.id), throwsA(anything));

    final reloaded = await repository.watchById(created.id).first;
    expect(reloaded, isNotNull);
    expect(reloaded!.name, 'Netflix');
  });
}

SubscriptionDraft _draft({
  required String name,
  int priceMinor = 1599,
  BillingCycle billingCycle = BillingCycle.monthly,
  required DateTime? nextRenewalDate,
  String? category,
  bool reminderEnabled = true,
  int reminderDaysBefore = 3,
  String? notes,
  SubscriptionStatus status = SubscriptionStatus.active,
}) {
  return SubscriptionDraft(
    name: name,
    priceMinor: priceMinor,
    billingCycle: billingCycle,
    nextRenewalDate: nextRenewalDate,
    category: category,
    reminderEnabled: reminderEnabled,
    reminderDaysBefore: reminderDaysBefore,
    notes: notes,
    status: status,
  );
}
