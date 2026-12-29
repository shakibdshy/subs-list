import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/subscriptions/domain/renewal_calculator.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

class ReminderOccurrence {
  const ReminderOccurrence({
    required this.subscription,
    required this.slot,
    required this.renewalDate,
    required this.fireTime,
  });

  final Subscription subscription;
  final int slot;
  final DateTime renewalDate;
  final DateTime fireTime;
}

abstract final class ReminderScheduler {
  static const int maxSlotsPerSubscription = 1000;
  static const String genericTitle = 'Upcoming subscription renewal';
  static const String genericBody =
      'You have a subscription renewing soon.';

  static List<ReminderOccurrence> upcomingOccurrences({
    required Iterable<Subscription> subscriptions,
    required DateTime now,
  }) {
    final nowLocal = now.toLocal();
    final today = dateOnly(nowLocal);
    final horizonEnd = _addMonthsClamped(nowLocal, 12);
    final horizonEndDate = dateOnly(horizonEnd);
    final occurrences = <ReminderOccurrence>[];

    for (final subscription in subscriptions) {
      if (subscription.status != SubscriptionStatus.active ||
          !subscription.reminderEnabled ||
          subscription.nextRenewalDate == null) {
        continue;
      }

      final renewalDates = RenewalCalculator.upcomingRenewalDatesInRange(
        anchorDate: subscription.anchorDate,
        cycle: subscription.billingCycle,
        start: today,
        end: DateTime(
          horizonEndDate.year,
          horizonEndDate.month,
          horizonEndDate.day + subscription.reminderDaysBefore + 1,
        ),
      );

      var slot = 0;
      for (final renewalDate in renewalDates) {
        if (slot >= maxSlotsPerSubscription) break;

        final fireTime = DateTime(
          renewalDate.year,
          renewalDate.month,
          renewalDate.day - subscription.reminderDaysBefore,
          9,
        );
        if (fireTime.isBefore(nowLocal) || fireTime.isAfter(horizonEnd)) {
          continue;
        }

        occurrences.add(
          ReminderOccurrence(
            subscription: subscription,
            slot: slot,
            renewalDate: renewalDate,
            fireTime: fireTime,
          ),
        );
        slot++;
      }
    }

    occurrences.sort((left, right) {
      final byTime = left.fireTime.compareTo(right.fireTime);
      if (byTime != 0) return byTime;
      final byNotificationId = left.subscription.notificationId.compareTo(
        right.subscription.notificationId,
      );
      if (byNotificationId != 0) return byNotificationId;
      return left.slot.compareTo(right.slot);
    });

    return occurrences;
  }

  static List<ScheduledNotification> buildSchedule({
    required Iterable<Subscription> subscriptions,
    required DateTime now,
    required ReminderPlatform platform,
    required bool showDetails,
    required Currency currency,
    required String localeName,
  }) {
    final occurrences = upcomingOccurrences(
      subscriptions: subscriptions,
      now: now,
    );
    final selected = occurrences.take(platform.maxScheduledReminders);

    return [
      for (final occurrence in selected)
        _toNotification(
          occurrence: occurrence,
          showDetails: showDetails,
          currency: currency,
          localeName: localeName,
        ),
    ];
  }

  static ScheduledNotification _toNotification({
    required ReminderOccurrence occurrence,
    required bool showDetails,
    required Currency currency,
    required String localeName,
  }) {
    final id =
        occurrence.subscription.notificationId * 1000 + occurrence.slot;

    if (!showDetails) {
      return ScheduledNotification(
        id: id,
        title: genericTitle,
        body: genericBody,
        scheduledAt: occurrence.fireTime,
      );
    }

    final subscription = occurrence.subscription;
    final daysBefore = subscription.reminderDaysBefore;
    final when = daysBefore == 0
        ? 'today'
        : 'in $daysBefore ${daysBefore == 1 ? 'day' : 'days'}';
    final price = formatMoney(
      minorUnits: subscription.priceMinor,
      currency: currency,
      localeName: localeName,
    );
    final renewalDate = DateFormat.yMMMd(
      localeName,
    ).format(occurrence.renewalDate);

    return ScheduledNotification(
      id: id,
      title: '${subscription.name} renews $when',
      body: '$price renews $when on $renewalDate.',
      scheduledAt: occurrence.fireTime,
    );
  }

  static DateTime _addMonthsClamped(DateTime value, int monthsToAdd) {
    final totalMonths = value.year * 12 + (value.month - 1) + monthsToAdd;
    final year = totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final day = math.min(value.day, lastDayOfMonth);
    return DateTime(
      year,
      month,
      day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    );
  }
}
