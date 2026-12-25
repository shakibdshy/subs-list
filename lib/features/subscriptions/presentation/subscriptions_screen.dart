import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_totals.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);
    final currency = ref.watch(baseCurrencyProvider);
    final localeName = ref.watch(deviceLocaleNameProvider);

    return Scaffold(
      key: const Key('subscriptions-screen'),
      body: subscriptionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: LoadErrorView(
            onRetry: () => ref.invalidate(subscriptionsProvider),
          ),
        ),
        data: (subscriptions) {
          if (subscriptions.isEmpty) {
            return const _EmptySubscriptions();
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
            children: [
              Text(
                'Subscriptions',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              for (final subscription in subscriptions)
                _SubscriptionRow(
                  subscription: subscription,
                  currency: currency,
                  localeName: localeName,
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-subscription-button'),
        onPressed: () => context.push('/subscriptions/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add Subscription'),
      ),
    );
  }
}

class _EmptySubscriptions extends StatelessWidget {
  const _EmptySubscriptions();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          key: const Key('subscriptions-empty-state'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.subscriptions_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No Subscriptions yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add your first Subscription to start tracking renewals.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.subscription,
    required this.currency,
    required this.localeName,
  });

  final Subscription subscription;
  final Currency currency;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = formatMoney(
      minorUnits: subscription.priceMinor,
      currency: currency,
      localeName: localeName,
    );
    final monthlyEquivalent = formatMoney(
      minorUnits: SubscriptionTotals.monthlyEquivalentMinor(subscription),
      currency: currency,
      localeName: localeName,
    );
    final nextRenewal = subscription.nextRenewalDate == null
        ? '—'
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(subscription.nextRenewalDate!);

    return Card(
      child: ListTile(
        key: Key('subscription-row-${subscription.id}'),
        title: Text(subscription.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (subscription.category != null)
              Text(subscription.category!, style: theme.textTheme.bodySmall),
            Text('$price · ${subscription.billingCycle.label}'),
            Text('Monthly Equivalent: $monthlyEquivalent'),
            Text('Next Renewal Date: $nextRenewal'),
          ],
        ),
        trailing: Chip(
          label: Text(subscription.status.label),
          visualDensity: VisualDensity.compact,
        ),
        onTap: () => context.push('/subscriptions/${subscription.id}'),
      ),
    );
  }
}
