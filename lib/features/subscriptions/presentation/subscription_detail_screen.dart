import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/reminder_lead_time.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

class SubscriptionDetailScreen extends ConsumerWidget {
  const SubscriptionDetailScreen({required this.subscriptionId, super.key});

  final String subscriptionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionAsync = ref.watch(
      subscriptionByIdProvider(subscriptionId),
    );
    final settings = ref.watch(appSettingsProvider).value;
    final currency = CurrencyCatalog.byCode(
      settings?.baseCurrencyCode ?? CurrencyCatalog.fallbackCode,
    );
    final localeName = ref.watch(deviceLocaleNameProvider);

    return Scaffold(
      key: const Key('subscription-detail-screen'),
      appBar: AppBar(title: const Text('Subscription')),
      body: subscriptionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: LoadErrorView(
            onRetry: () => ref.invalidate(
              subscriptionByIdProvider(subscriptionId),
            ),
          ),
        ),
        data: (subscription) {
          if (subscription == null) {
            return const Center(child: Text('Subscription not found.'));
          }

          return _SubscriptionDetails(
            subscription: subscription,
            currency: currency,
            localeName: localeName,
          );
        },
      ),
    );
  }
}

class _SubscriptionDetails extends StatelessWidget {
  const _SubscriptionDetails({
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
    final localizations = MaterialLocalizations.of(context);
    final price = formatMoney(
      minorUnits: subscription.priceMinor,
      currency: currency,
      localeName: localeName,
    );
    final anchorDate = localizations.formatMediumDate(
      subscription.anchorDate,
    );
    final nextRenewalDate = subscription.nextRenewalDate == null
        ? '—'
        : localizations.formatMediumDate(subscription.nextRenewalDate!);
    final reminder = subscription.reminderEnabled
        ? 'Enabled · ${reminderLeadTimeLabel(subscription.reminderDaysBefore)}'
        : 'Off';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            subscription.name,
            key: const Key('subscription-detail-name'),
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          _DetailCard(
            children: [
              _DetailRow(label: 'Category', value: subscription.category ?? '—'),
              _DetailRow(
                label: 'Price',
                value: '$price · ${subscription.billingCycle.label}',
              ),
              _DetailRow(
                label: 'Billing Cycle',
                value: subscription.billingCycle.label,
              ),
              _DetailRow(label: 'Anchor Date', value: anchorDate),
              _DetailRow(label: 'Next Renewal Date', value: nextRenewalDate),
              _DetailRow(label: 'Status', value: subscription.status.label),
              _DetailRow(label: 'Reminder', value: reminder),
              _DetailRow(label: 'Notes', value: subscription.notes ?? '—'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < children.length; index++) ...[
              if (index > 0) const Divider(height: 24),
              children[index],
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
