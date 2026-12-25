import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/core/widgets/loading_view.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/renewal_calculator.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_totals.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);
    final currency = ref.watch(baseCurrencyProvider);
    final localeName = ref.watch(deviceLocaleNameProvider);
    final today = ref.watch(currentDateProvider);

    return Scaffold(
      key: const Key('home-screen'),
      body: subscriptionsAsync.when(
        loading: () => const LoadingView(label: 'Loading Home'),
        error: (error, stackTrace) => Center(
          child: LoadErrorView(
            title: "Subs List couldn't load your Subscriptions.",
            onRetry: () => retrySubscriptionData(ref),
          ),
        ),
        data: (subscriptions) => _HomeContent(
          subscriptions: subscriptions,
          currency: currency,
          localeName: localeName,
          today: today,
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.subscriptions,
    required this.currency,
    required this.localeName,
    required this.today,
  });

  final List<Subscription> subscriptions;
  final Currency currency;
  final String localeName;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    if (subscriptions.isEmpty) {
      return _HomeEmpty(onAdd: () => context.push('/subscriptions/new'));
    }

    final active = subscriptions
        .where(
          (subscription) =>
              subscription.status == SubscriptionStatus.active,
        )
        .toList();
    final monthlyTotal = SubscriptionTotals.monthlyTotalMinor(subscriptions);
    final yearlyTotal = SubscriptionTotals.yearlyTotalMinor(subscriptions);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Home', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final monthlyCard = _TotalCard(
              key: const Key('home-monthly-total'),
              label: 'Monthly Total',
              amount: formatMoney(
                minorUnits: monthlyTotal,
                currency: currency,
                localeName: localeName,
              ),
            );
            final yearlyCard = _TotalCard(
              key: const Key('home-yearly-total'),
              label: 'Yearly Total',
              amount: formatMoney(
                minorUnits: yearlyTotal,
                currency: currency,
                localeName: localeName,
              ),
            );
            final largeText =
                MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;
            if (largeText || constraints.maxWidth < 340) {
              return Column(
                children: [
                  monthlyCard,
                  const SizedBox(height: 12),
                  yearlyCard,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: monthlyCard),
                const SizedBox(width: 12),
                Expanded(child: yearlyCard),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        if (active.isEmpty)
          _NoActiveSubscriptions(
            onViewSubscriptions: () => context.go('/subscriptions'),
          )
        else ...[
          _NextRenewalCard(
            subscription: active.first,
            currency: currency,
            localeName: localeName,
            today: today,
          ),
          const SizedBox(height: 24),
          Text(
            'Upcoming Renewals',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Column(
            key: const Key('home-upcoming-list'),
            children: [
              for (final subscription in active.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _UpcomingSubscriptionCard(
                    key: Key('home-upcoming-${subscription.id}'),
                    subscription: subscription,
                    currency: currency,
                    localeName: localeName,
                    today: today,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('home-view-all-subscriptions'),
              onPressed: () => context.go('/subscriptions'),
              child: const Text('View all Subscriptions'),
            ),
          ),
        ],
      ],
    );
  }
}

class _HomeEmpty extends StatelessWidget {
  const _HomeEmpty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0.0, constraints.maxHeight - 48),
            ),
            child: Center(
              child: Column(
                key: const Key('home-empty-state'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.dashboard_outlined,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Subscriptions yet',
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first Subscription to see your Monthly Total, '
                    'Yearly Total, and upcoming renewals here.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const Key('home-add-subscription-button'),
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Subscription'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NoActiveSubscriptions extends StatelessWidget {
  const _NoActiveSubscriptions({required this.onViewSubscriptions});

  final VoidCallback onViewSubscriptions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      key: const Key('home-no-active-state'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('No Active Subscriptions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Paused and Canceled Subscriptions are excluded from totals and '
              'upcoming renewals.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              key: const Key('home-view-subscriptions-button'),
              onPressed: onViewSubscriptions,
              child: const Text('View Subscriptions'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.label, required this.amount, super.key});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: theme.textTheme.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _NextRenewalCard extends StatelessWidget {
  const _NextRenewalCard({
    required this.subscription,
    required this.currency,
    required this.localeName,
    required this.today,
  });

  final Subscription subscription;
  final Currency currency;
  final String localeName;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueSoon = RenewalCalculator.isDueSoon(
      subscription: subscription,
      today: today,
    );
    final nextDate = _nextRenewalDateLabel(context, subscription);
    final monthlyEquivalent = _monthlyEquivalentLabel(
      subscription,
      currency,
      localeName,
    );

    return Card(
      key: const Key('home-next-renewal'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Next Renewal Date',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    subscription.name,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (dueSoon)
                  const _DueSoonBadge(
                    key: Key('home-next-renewal-due-soon'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              nextDate,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '$monthlyEquivalent / month',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingSubscriptionCard extends StatelessWidget {
  const _UpcomingSubscriptionCard({
    required this.subscription,
    required this.currency,
    required this.localeName,
    required this.today,
    super.key,
  });

  final Subscription subscription;
  final Currency currency;
  final String localeName;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final dueSoon = RenewalCalculator.isDueSoon(
      subscription: subscription,
      today: today,
    );
    final nextDate = _nextRenewalDateLabel(context, subscription);
    final monthlyEquivalent = _monthlyEquivalentLabel(
      subscription,
      currency,
      localeName,
    );

    return Card(
      child: ListTile(
        title: Text(subscription.name),
        subtitle: Text('$nextDate · $monthlyEquivalent / month'),
        trailing: dueSoon ? const _DueSoonBadge() : null,
        onTap: () => context.push('/subscriptions/${subscription.id}'),
      ),
    );
  }
}

class _DueSoonBadge extends StatelessWidget {
  const _DueSoonBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Chip(
      label: const Text('Due Soon'),
      visualDensity: VisualDensity.compact,
      backgroundColor: theme.colorScheme.tertiaryContainer,
      side: BorderSide.none,
    );
  }
}

String _nextRenewalDateLabel(
  BuildContext context,
  Subscription subscription,
) {
  final nextRenewalDate = subscription.nextRenewalDate;
  if (nextRenewalDate == null) return '—';
  return MaterialLocalizations.of(context).formatMediumDate(nextRenewalDate);
}

String _monthlyEquivalentLabel(
  Subscription subscription,
  Currency currency,
  String localeName,
) {
  return formatMoney(
    minorUnits: SubscriptionTotals.monthlyEquivalentMinor(subscription),
    currency: currency,
    localeName: localeName,
  );
}
