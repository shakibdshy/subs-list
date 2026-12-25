import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/notifications/reminder_permission_flow.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/core/notifications/reminder_sync_status.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/core/widgets/loading_view.dart';
import 'package:subs_list/core/widgets/reminder_rationale_dialog.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/reminder_lead_time.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/renewal_calculator.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_totals.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

class SubscriptionDetailScreen extends ConsumerWidget {
  const SubscriptionDetailScreen({required this.subscriptionId, super.key});

  final String subscriptionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionAsync = ref.watch(
      subscriptionByIdProvider(subscriptionId),
    );
    final subscription = subscriptionAsync.value;
    final currency = ref.watch(baseCurrencyProvider);
    final localeName = ref.watch(deviceLocaleNameProvider);
    final syncStatus = ref.watch(reminderSyncStatusProvider);
    final today = ref.watch(currentDateProvider);

    return Scaffold(
      key: const Key('subscription-detail-screen'),
      appBar: AppBar(
        title: const Text('Subscription'),
        actions: [
          if (subscription != null)
            IconButton(
              key: const Key('edit-subscription-button'),
              tooltip: 'Edit Subscription',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.push('/subscriptions/${subscription.id}/edit'),
            ),
        ],
      ),
      body: subscriptionAsync.when(
        loading: () => const LoadingView(label: 'Loading Subscription'),
        error: (error, stackTrace) => Center(
          child: LoadErrorView(
            title: "Subs List couldn't load this Subscription.",
            onRetry: () {
              retrySubscriptionData(ref);
              ref.invalidate(subscriptionByIdProvider(subscriptionId));
            },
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
            today: today,
            syncStatus: syncStatus,
            onRetryReminders: () =>
                _retryReminders(context, ref, subscription.id),
          );
        },
      ),
    );
  }

  Future<void> _retryReminders(
    BuildContext context,
    WidgetRef ref,
    String subscriptionId,
  ) async {
    final result = await ref
        .read(reminderSyncControllerProvider)
        .manualRetry(
          showRationale: () => showReminderRationaleDialog(context),
          subscriptionId: subscriptionId,
        );
    if (!context.mounted) return;
    if (result == ReminderPermissionResult.denied ||
        result == ReminderPermissionResult.alreadyDenied) {
      showReminderDeniedNotice(context);
    } else if (result == ReminderPermissionResult.failed) {
      showReminderPermissionFailedNotice(context);
    }
  }
}

class _SubscriptionDetails extends StatelessWidget {
  const _SubscriptionDetails({
    required this.subscription,
    required this.currency,
    required this.localeName,
    required this.today,
    required this.syncStatus,
    required this.onRetryReminders,
  });

  final Subscription subscription;
  final Currency currency;
  final String localeName;
  final DateTime today;
  final ReminderSyncStatus syncStatus;
  final VoidCallback onRetryReminders;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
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
    final yearlyEquivalent = formatMoney(
      minorUnits: SubscriptionTotals.yearlyEquivalentMinor(subscription),
      currency: currency,
      localeName: localeName,
    );
    final anchorDate = localizations.formatMediumDate(subscription.anchorDate);
    final nextRenewalDate = subscription.nextRenewalDate == null
        ? '—'
        : localizations.formatMediumDate(subscription.nextRenewalDate!);
    final reminder = subscription.reminderEnabled
        ? 'Enabled · ${reminderLeadTimeLabel(subscription.reminderDaysBefore)}'
        : 'Off';

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      subscription.name,
                      key: const Key('subscription-detail-name'),
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  if (RenewalCalculator.isDueSoon(
                    subscription: subscription,
                    today: today,
                  ))
                    Padding(
                      padding: const EdgeInsets.only(left: 12, top: 4),
                      child: Chip(
                        key: const Key('subscription-detail-due-soon'),
                        label: const Text('Due Soon'),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: theme.colorScheme.tertiaryContainer,
                        side: BorderSide.none,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _DetailCard(
                children: [
                  _DetailRow(
                    label: 'Category',
                    value: subscription.category ?? '—',
                  ),
                  _DetailRow(
                    label: 'Price',
                    value: '$price · ${subscription.billingCycle.label}',
                  ),
                  _DetailRow(
                    label: 'Billing Cycle',
                    value: subscription.billingCycle.label,
                  ),
                  _DetailRow(
                    label: 'Monthly Equivalent',
                    value: monthlyEquivalent,
                  ),
                  _DetailRow(
                    label: 'Yearly Equivalent',
                    value: yearlyEquivalent,
                  ),
                  _DetailRow(label: 'Anchor Date', value: anchorDate),
                  _DetailRow(
                    label: 'Next Renewal Date',
                    value: nextRenewalDate,
                  ),
                  _DetailRow(label: 'Status', value: subscription.status.label),
                  _DetailRow(label: 'Reminder', value: reminder),
                  _DetailRow(label: 'Notes', value: subscription.notes ?? '—'),
                ],
              ),
              if (syncStatus.affectsSubscription(subscription.id)) ...[
                const SizedBox(height: 16),
                _ReminderSyncError(
                  message:
                      syncStatus.message ??
                      ReminderSyncStatus.defaultFailureMessage,
                  onRetry: onRetryReminders,
                ),
              ],
              const SizedBox(height: 24),
              _SubscriptionActions(subscription: subscription),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderSyncError extends StatelessWidget {
  const _ReminderSyncError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      key: const Key('detail-reminder-sync-error'),
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(
              key: const Key('detail-retry-reminders'),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionActions extends ConsumerWidget {
  const _SubscriptionActions({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCanceled = subscription.status == SubscriptionStatus.canceled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (subscription.status == SubscriptionStatus.active)
          FilledButton.tonalIcon(
            key: const Key('pause-subscription-button'),
            onPressed: () => _runAction(context, () async {
              await ref
                  .read(subscriptionRepositoryProvider)
                  .pause(subscription.id);
              await ref
                  .read(reminderSyncControllerProvider)
                  .sync(subscriptionId: subscription.id);
            }),
            icon: const Icon(Icons.pause_outlined),
            label: const Text('Pause Subscription'),
          ),
        if (subscription.status == SubscriptionStatus.paused)
          FilledButton.tonalIcon(
            key: const Key('resume-subscription-button'),
            onPressed: () => _runAction(context, () async {
              await ref
                  .read(subscriptionRepositoryProvider)
                  .resume(subscription.id);
              await ref
                  .read(reminderSyncControllerProvider)
                  .sync(subscriptionId: subscription.id);
            }),
            icon: const Icon(Icons.play_arrow_outlined),
            label: const Text('Resume Subscription'),
          ),
        if (!isCanceled) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('cancel-subscription-button'),
            onPressed: () => _confirmCancel(context, ref),
            icon: const Icon(Icons.block_outlined),
            label: const Text('Mark canceled'),
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('delete-subscription-button'),
          onPressed: () => _confirmDelete(context, ref),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete Subscription'),
        ),
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    if (!await _confirm(
      context,
      title: 'Mark Subscription canceled?',
      content:
          'This removes its Next Renewal Date and stops its schedule. You can '
          'reactivate it by editing and choosing a new Next Renewal Date.',
      confirmLabel: 'Mark canceled',
      confirmKey: const Key('confirm-cancel-subscription'),
    )) {
      return;
    }
    if (!context.mounted) return;

    await _runAction(context, () async {
      await ref.read(subscriptionRepositoryProvider).cancel(subscription.id);
      await ref
          .read(reminderSyncControllerProvider)
          .sync(subscriptionId: subscription.id);
    });
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    if (!await _confirm(
      context,
      title: 'Delete Subscription?',
      content:
          'This permanently removes the Subscription and cannot be undone.',
      confirmLabel: 'Delete',
      confirmKey: const Key('confirm-delete-subscription'),
    )) {
      return;
    }
    if (!context.mounted) return;

    await _runAction(context, () async {
      await ref.read(subscriptionRepositoryProvider).delete(subscription.id);
      await ref
          .read(reminderSyncControllerProvider)
          .sync(subscriptionId: subscription.id);
      if (!context.mounted) return;
      context.go('/subscriptions');
    });
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String content,
    required String confirmLabel,
    required Key confirmKey,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: confirmKey,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    return confirmed == true && context.mounted;
  }

  Future<void> _runAction(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (_) {
      if (!context.mounted) return;
      _showError(context);
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not update the Subscription. Please try again.'),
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
