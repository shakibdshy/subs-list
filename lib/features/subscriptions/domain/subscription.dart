import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

class SubscriptionDraft {
  const SubscriptionDraft({
    required this.name,
    required this.priceMinor,
    required this.billingCycle,
    required this.nextRenewalDate,
    required this.category,
    required this.reminderEnabled,
    required this.reminderDaysBefore,
    required this.notes,
  });

  final String name;
  final int priceMinor;
  final BillingCycle billingCycle;
  final DateTime nextRenewalDate;
  final String? category;
  final bool reminderEnabled;
  final int reminderDaysBefore;
  final String? notes;
}

class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.priceMinor,
    required this.billingCycle,
    required this.anchorDate,
    required this.nextRenewalDate,
    required this.category,
    required this.reminderEnabled,
    required this.reminderDaysBefore,
    required this.status,
    required this.notes,
    required this.notificationId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int priceMinor;
  final BillingCycle billingCycle;
  final DateTime anchorDate;
  final DateTime? nextRenewalDate;
  final String? category;
  final bool reminderEnabled;
  final int reminderDaysBefore;
  final SubscriptionStatus status;
  final String? notes;
  final int notificationId;
  final DateTime createdAt;
  final DateTime updatedAt;
}
