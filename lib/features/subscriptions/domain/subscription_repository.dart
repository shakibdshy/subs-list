import 'package:subs_list/features/subscriptions/domain/subscription.dart';

abstract interface class SubscriptionRepository {
  Future<Subscription> create(SubscriptionDraft draft);

  Stream<List<Subscription>> watchSubscriptions();

  Stream<Subscription?> watchById(String id);
}
