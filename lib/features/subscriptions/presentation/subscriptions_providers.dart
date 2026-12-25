import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_repository.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return DriftSubscriptionRepository(ref.watch(appDatabaseProvider));
});

final subscriptionsProvider = StreamProvider<List<Subscription>>((ref) {
  return ref.watch(subscriptionRepositoryProvider).watchSubscriptions();
});

final subscriptionByIdProvider = StreamProvider.family<Subscription?, String>((
  ref,
  id,
) {
  return ref.watch(subscriptionRepositoryProvider).watchById(id);
});

class SubscriptionController {
  const SubscriptionController(this._ref);

  final Ref _ref;

  Future<Subscription> create(SubscriptionDraft draft) {
    return _ref.read(subscriptionRepositoryProvider).create(draft);
  }
}

final subscriptionControllerProvider = Provider<SubscriptionController>((ref) {
  return SubscriptionController(ref);
});
