import 'package:subs_list/features/subscriptions/domain/subscription.dart';

abstract interface class SubscriptionRepository {
  Future<Subscription> create(SubscriptionDraft draft);

  Future<Subscription> update(String id, SubscriptionDraft draft);

  Future<Subscription> pause(String id);

  Future<Subscription> resume(String id);

  Future<Subscription> cancel(String id);

  Future<void> delete(String id);

  Future<void> normalizeSchedules({required DateTime today});

  Future<List<Subscription>> listAll();

  Stream<List<Subscription>> watchSubscriptions();

  Stream<Subscription?> watchById(String id);
}
