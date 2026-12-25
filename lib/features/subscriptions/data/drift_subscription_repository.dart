import 'dart:math';

import 'package:drift/drift.dart';
import 'package:subs_list/core/database/app_database.dart' as db;
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_repository.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_validation.dart';
import 'package:uuid/uuid.dart';

class DriftSubscriptionRepository implements SubscriptionRepository {
  DriftSubscriptionRepository(this._database, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final db.AppDatabase _database;
  final DateTime Function() _now;
  final Uuid _uuid = const Uuid();
  final Random _random = Random();

  @override
  Future<Subscription> create(SubscriptionDraft draft) {
    return _database.transaction(() async {
      final currentTime = _now();
      validateSubscriptionDraft(
        draft,
        today: dateOnly(currentTime.toLocal()),
      );

      final id = _uuid.v4();
      final now = currentTime.toUtc();
      final nowMillis = now.millisecondsSinceEpoch;
      final name = normalizeName(draft.name);
      final category = normalizeCategory(draft.category);
      final notes = normalizeNotes(draft.notes);
      final nextRenewalDate = dateOnly(draft.nextRenewalDate);
      final notificationId = await _nextNotificationId();

      await _database
          .into(_database.subscriptions)
          .insert(
            db.SubscriptionsCompanion.insert(
              id: id,
              name: name,
              priceMinor: draft.priceMinor,
              cycleCount: draft.billingCycle.count,
              cycleUnit: draft.billingCycle.unit.name,
              anchorDate: formatIsoDate(nextRenewalDate),
              nextRenewalDate: Value(formatIsoDate(nextRenewalDate)),
              category: Value(category),
              reminderEnabled: Value(draft.reminderEnabled),
              reminderDaysBefore: Value(draft.reminderDaysBefore),
              status: Value(SubscriptionStatus.active.name),
              notes: Value(notes),
              notificationId: notificationId,
              createdAt: nowMillis,
              updatedAt: nowMillis,
            ),
          );

      return Subscription(
        id: id,
        name: name,
        priceMinor: draft.priceMinor,
        billingCycle: draft.billingCycle,
        anchorDate: nextRenewalDate,
        nextRenewalDate: nextRenewalDate,
        category: category,
        reminderEnabled: draft.reminderEnabled,
        reminderDaysBefore: draft.reminderDaysBefore,
        status: SubscriptionStatus.active,
        notes: notes,
        notificationId: notificationId,
        createdAt: now,
        updatedAt: now,
      );
    });
  }

  @override
  Stream<List<Subscription>> watchSubscriptions() {
    return _database.select(_database.subscriptions).watch().map((rows) {
      final subscriptions = rows.map((row) => row.toDomain()).toList()
        ..sort(_compareSubscriptions);
      return subscriptions;
    });
  }

  @override
  Stream<Subscription?> watchById(String id) {
    return (_database.select(_database.subscriptions)
          ..where((table) => table.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row?.toDomain());
  }

  Future<int> _nextNotificationId() async {
    for (var attempt = 0; attempt < 50; attempt++) {
      final candidate = _random.nextInt(2000000) + 1;
      final existing =
          await (_database.select(_database.subscriptions)
                ..where((table) => table.notificationId.equals(candidate)))
              .getSingleOrNull();
      if (existing == null) return candidate;
    }

    throw StateError('Unable to allocate a unique notification ID.');
  }

  int _compareSubscriptions(Subscription left, Subscription right) {
    final leftDate = left.nextRenewalDate;
    final rightDate = right.nextRenewalDate;

    if (leftDate == null && rightDate != null) return 1;
    if (leftDate != null && rightDate == null) return -1;
    if (leftDate != null && rightDate != null) {
      final byDate = leftDate.compareTo(rightDate);
      if (byDate != 0) return byDate;
    }

    return left.name.toLowerCase().compareTo(right.name.toLowerCase());
  }
}

extension on db.SubscriptionRow {
  Subscription toDomain() {
    return Subscription(
      id: id,
      name: name,
      priceMinor: priceMinor,
      billingCycle: BillingCycle(
        count: cycleCount,
        unit: BillingCycleUnit.fromName(cycleUnit),
      ),
      anchorDate: parseIsoDate(anchorDate),
      nextRenewalDate: nextRenewalDate == null
          ? null
          : parseIsoDate(nextRenewalDate!),
      category: category,
      reminderEnabled: reminderEnabled,
      reminderDaysBefore: reminderDaysBefore,
      status: SubscriptionStatus.fromName(status),
      notes: notes,
      notificationId: notificationId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true),
    );
  }
}
