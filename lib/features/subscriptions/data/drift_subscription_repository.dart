import 'dart:math';

import 'package:drift/drift.dart';
import 'package:subs_list/core/database/app_database.dart' as db;
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/renewal_calculator.dart';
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
      final today = dateOnly(currentTime.toLocal());
      validateSubscriptionDraft(draft, today: today);
      if (draft.status == SubscriptionStatus.canceled) {
        throw ArgumentError('A new Subscription cannot be Canceled.');
      }

      final nextRenewalDate = dateOnly(draft.nextRenewalDate!);
      final id = _uuid.v4();
      final now = currentTime.toUtc();
      final nowMillis = now.millisecondsSinceEpoch;
      final name = normalizeName(draft.name);
      final category = normalizeCategory(draft.category);
      final notes = normalizeNotes(draft.notes);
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
              status: Value(draft.status.name),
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
        status: draft.status,
        notes: notes,
        notificationId: notificationId,
        createdAt: now,
        updatedAt: now,
      );
    });
  }

  @override
  Future<Subscription> update(String id, SubscriptionDraft draft) {
    return _database.transaction(() async {
      final existing = await _getExisting(id);
      final currentTime = _now();
      final today = dateOnly(currentTime.toLocal());
      validateSubscriptionDraft(draft, today: today);

      final now = currentTime.toUtc();
      final name = normalizeName(draft.name);
      final category = normalizeCategory(draft.category);
      final notes = normalizeNotes(draft.notes);

      final DateTime anchorDate;
      final DateTime? nextRenewalDate;

      if (draft.status == SubscriptionStatus.canceled) {
        anchorDate = existing.anchorDate;
        nextRenewalDate = null;
      } else {
        final requestedNext = dateOnly(draft.nextRenewalDate!);
        final existingNext = existing.nextRenewalDate;
        final cycleChanged =
            draft.billingCycle.count != existing.billingCycle.count ||
            draft.billingCycle.unit != existing.billingCycle.unit;
        final dateChanged =
            existingNext == null || dateOnly(existingNext) != requestedNext;
        final reactivating = existing.status == SubscriptionStatus.canceled;

        final scheduleAnchor = cycleChanged || dateChanged || reactivating
            ? requestedNext
            : existing.anchorDate;
        anchorDate = scheduleAnchor;
        nextRenewalDate = RenewalCalculator.normalizeNextRenewalDate(
          anchorDate: scheduleAnchor,
          cycle: draft.billingCycle,
          today: today,
        );
      }

      final updated = existing.copyWith(
        name: name,
        priceMinor: draft.priceMinor,
        billingCycle: draft.billingCycle,
        anchorDate: anchorDate,
        nextRenewalDate: nextRenewalDate,
        clearNextRenewalDate: nextRenewalDate == null,
        category: category,
        clearCategory: category == null,
        reminderEnabled: draft.reminderEnabled,
        reminderDaysBefore: draft.reminderDaysBefore,
        status: draft.status,
        notes: notes,
        clearNotes: notes == null,
        updatedAt: now,
      );

      await _writeExisting(updated);
      return updated;
    });
  }

  @override
  Future<Subscription> pause(String id) {
    return _setStatus(id, SubscriptionStatus.paused);
  }

  @override
  Future<Subscription> resume(String id) {
    return _setStatus(id, SubscriptionStatus.active);
  }

  @override
  Future<Subscription> cancel(String id) {
    return _setStatus(id, SubscriptionStatus.canceled);
  }

  @override
  Future<void> delete(String id) {
    return _database.transaction(() async {
      await (_database.delete(_database.subscriptions)
            ..where((table) => table.id.equals(id)))
          .go();
    });
  }

  @override
  Future<void> normalizeSchedules({required DateTime today}) {
    return _database.transaction(() async {
      final todayDate = dateOnly(today);
      final rows = await _database.select(_database.subscriptions).get();

      for (final row in rows) {
        final subscription = row.toDomain();
        if (subscription.status == SubscriptionStatus.canceled) continue;

        final normalized = RenewalCalculator.normalizeNextRenewalDate(
          anchorDate: subscription.anchorDate,
          cycle: subscription.billingCycle,
          today: todayDate,
        );
        final existingNext = subscription.nextRenewalDate;
        if (existingNext == null || dateOnly(existingNext) != normalized) {
          await (_database.update(_database.subscriptions)
                ..where((table) => table.id.equals(subscription.id)))
              .write(
                db.SubscriptionsCompanion(
                  nextRenewalDate: Value(formatIsoDate(normalized)),
                ),
              );
        }
      }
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

  Future<Subscription> _setStatus(String id, SubscriptionStatus target) {
    return _database.transaction(() async {
      final existing = await _getExisting(id);
      final currentTime = _now();
      final today = dateOnly(currentTime.toLocal());

      final DateTime? nextRenewalDate;
      if (target == SubscriptionStatus.canceled) {
        nextRenewalDate = null;
      } else {
        if (existing.status == SubscriptionStatus.canceled) {
          throw StateError(
            target == SubscriptionStatus.paused
                ? 'Canceled Subscriptions cannot be paused.'
                : 'Reactivate a Canceled Subscription by editing it with a '
                      'new Next Renewal Date.',
          );
        }
        nextRenewalDate = RenewalCalculator.normalizeNextRenewalDate(
          anchorDate: existing.anchorDate,
          cycle: existing.billingCycle,
          today: today,
        );
      }

      final updated = existing.copyWith(
        status: target,
        nextRenewalDate: nextRenewalDate,
        clearNextRenewalDate: nextRenewalDate == null,
        updatedAt: currentTime.toUtc(),
      );

      await _writeExisting(updated);
      return updated;
    });
  }

  Future<Subscription> _getExisting(String id) async {
    final row = await (_database.select(_database.subscriptions)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    if (row == null) {
      throw StateError('Subscription not found.');
    }
    return row.toDomain();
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

  Future<void> _writeExisting(Subscription subscription) {
    return (_database.update(_database.subscriptions)
          ..where((table) => table.id.equals(subscription.id)))
        .write(
          db.SubscriptionsCompanion(
            name: Value(subscription.name),
            priceMinor: Value(subscription.priceMinor),
            cycleCount: Value(subscription.billingCycle.count),
            cycleUnit: Value(subscription.billingCycle.unit.name),
            anchorDate: Value(formatIsoDate(subscription.anchorDate)),
            nextRenewalDate: Value(
              subscription.nextRenewalDate == null
                  ? null
                  : formatIsoDate(subscription.nextRenewalDate!),
            ),
            category: Value(subscription.category),
            reminderEnabled: Value(subscription.reminderEnabled),
            reminderDaysBefore: Value(subscription.reminderDaysBefore),
            status: Value(subscription.status.name),
            notes: Value(subscription.notes),
            updatedAt: Value(subscription.updatedAt.millisecondsSinceEpoch),
          ),
        );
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
