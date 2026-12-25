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

  Subscription copyWith({
    String? id,
    String? name,
    int? priceMinor,
    BillingCycle? billingCycle,
    DateTime? anchorDate,
    DateTime? nextRenewalDate,
    bool clearNextRenewalDate = false,
    String? category,
    bool clearCategory = false,
    bool? reminderEnabled,
    int? reminderDaysBefore,
    SubscriptionStatus? status,
    String? notes,
    bool clearNotes = false,
    int? notificationId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      priceMinor: priceMinor ?? this.priceMinor,
      billingCycle: billingCycle ?? this.billingCycle,
      anchorDate: anchorDate ?? this.anchorDate,
      nextRenewalDate: clearNextRenewalDate
          ? null
          : nextRenewalDate ?? this.nextRenewalDate,
      category: clearCategory ? null : category ?? this.category,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      status: status ?? this.status,
      notes: clearNotes ? null : notes ?? this.notes,
      notificationId: notificationId ?? this.notificationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
