import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

void retrySettingsAndDatabase(WidgetRef ref) {
  ref.invalidate(appDatabaseProvider);
  ref.invalidate(settingsRepositoryProvider);
  ref.invalidate(appSettingsProvider);
}

void retrySubscriptionData(WidgetRef ref) {
  retrySettingsAndDatabase(ref);
  ref.invalidate(subscriptionRepositoryProvider);
  ref.invalidate(subscriptionsProvider);
}
