import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/notifications/reminder_permission_flow.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/core/notifications/reminder_sync_status.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/core/widgets/loading_view.dart';
import 'package:subs_list/core/widgets/reminder_rationale_dialog.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/reminder_lead_time.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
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
      backgroundColor: Colors.transparent,
      body: AmbientBackdrop(
        child: Column(
          children: [
            _DetailHeader(
              onEdit: subscription == null
                  ? null
                  : () =>
                        context.push('/subscriptions/${subscription.id}/edit'),
            ),
            Expanded(
              child: subscriptionAsync.when(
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
            ),
          ],
        ),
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

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.onEdit});

  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 768;

    void back() {
      final router = GoRouter.maybeOf(context);
      if (router == null) return;
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/subscriptions');
      }
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.glassLowFill.withValues(alpha: 0.78),
            border: Border(bottom: BorderSide(color: p.cardBorder)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 32 : 12,
                vertical: 8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 896),
                  child: Row(
                    children: [
                      Tooltip(
                        message: 'Back',
                        // Desktop already shows "Back to Subscriptions".
                        excludeFromSemantics: wide,
                        child: Semantics(
                          button: true,
                          label: wide ? null : 'Back',
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              key: const Key('detail-back-button'),
                              borderRadius: BorderRadius.circular(12),
                              onTap: back,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: wide ? 10 : 12,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        AppIcons.arrowBack,
                                        size: 20,
                                        color: p.onSurface,
                                      ),
                                      if (wide) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          'Back to Subscriptions',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                color: p.onSurfaceVariant,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!wide)
                        Expanded(
                          child: Text(
                            // Mockup: `font-title text-title-lg`.
                            'Subscription',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: p.onSurface,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      if (wide)
                        const ThemeToggleButton()
                      else
                        const ThemeToggleButton(compact: true),
                      const SizedBox(width: 8),
                      // Mockup: an "Edit" action matching the header controls.
                      // Semantics(button) wraps the Tooltip (like IconButton)
                      // so the tooltip merges into the button's semantics node.
                      Semantics(
                        button: true,
                        child: Tooltip(
                          message: 'Edit Subscription',
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: const Key('edit-subscription-button'),
                              borderRadius: BorderRadius.circular(12),
                              onTap: onEdit,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                child: Center(
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  child: Container(
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (wide) ...[
                                          Icon(
                                            AppIcons.edit,
                                            size: 18,
                                            color: p.onPrimary,
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Text(
                                          'Edit',
                                          style: TextStyle(
                                            fontFamily: 'Instrument Sans',
                                            fontSize: wide ? 14 : 12,
                                            height: wide ? 20 / 14 : 16 / 12,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.1,
                                            color: p.onPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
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

  String _money(int minorUnits) => formatMoney(
    minorUnits: minorUnits,
    currency: currency,
    localeName: localeName,
  );

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    final price = _money(subscription.priceMinor);
    final monthlyEquivalent = _money(
      SubscriptionTotals.monthlyEquivalentMinor(subscription),
    );
    final yearlyEquivalent = _money(
      SubscriptionTotals.yearlyEquivalentMinor(subscription),
    );
    final p = context.calm;
    final next = subscription.nextRenewalDate;
    final anchorDate = MaterialLocalizations.of(context)
        .formatMediumDate(subscription.anchorDate);
    final nextRenewalDate = next == null ? '—' : shortDate(next);
    final reminder = subscription.reminderEnabled
        ? reminderLeadTimeLabel(subscription.reminderDaysBefore, compact: true)
        : 'Off';
    // The mockup's "Scheduled" caption is only true when a reminder really
    // is scheduled, which permission and platform decide. The caption states
    // the setting instead, with the day its lead time opens on desktop.
    String monthDay(DateTime value) =>
        '${shortMonthNames[value.month - 1]} ${value.day}';
    final reminderCaption = subscription.reminderEnabled && next != null
        ? 'Enabled${wide ? ' · Due Soon from ${monthDay(DateTime(next.year, next.month, next.day - subscription.reminderDaysBefore))}' : ''}'
        : null;
    final cycle = subscription.billingCycle;
    final dueSoon = RenewalCalculator.isDueSoon(
      subscription: subscription,
      today: today,
    );
    // Mockup: "Every 27th" on the phone, "Renews on the 27th" on desktop.
    // Only single-period cycles renew on a fixed day or date.
    final String? cycleCaption;
    if (next == null) {
      cycleCaption = 'No Next Renewal Date';
    } else if (cycle.count != 1) {
      cycleCaption = null;
    } else {
      final on = wide ? 'Renews on' : 'Every';
      cycleCaption = switch (cycle.unit) {
        BillingCycleUnit.month =>
          wide ? '$on the ${_ordinal(next.day)}' : '$on ${_ordinal(next.day)}',
        BillingCycleUnit.year =>
          '$on ${shortMonthNames[next.month - 1]} ${next.day}',
        BillingCycleUnit.week => '$on ${weekdayNames[next.weekday - 1]}',
        BillingCycleUnit.day => null,
      };
    }

    final attributes = <_AttributeData>[
      // Mockup: the countdown is tertiary whether or not it is Due Soon.
      _AttributeData(
        label: 'Next Renewal Date',
        value: nextRenewalDate,
        caption: next == null ? null : _renewalCountdown(today, next),
        captionColor: p.tertiary,
      ),
      _AttributeData(
        label: 'Billing Cycle',
        value: cycle.label,
        caption: cycleCaption,
      ),
      _AttributeData(
        label: 'Reminder',
        value: reminder,
        caption: reminderCaption,
        captionColor: p.primary,
        // The card's label supplies "Reminder", so the value drops the
        // trailing "renewal" per the mockup. Keep the unabridged wording in
        // the tree (hidden and out of semantics) for compatibility with
        // consumers of the canonical lead-time label.
        compatibilityLabel: subscription.reminderEnabled
            ? reminderLeadTimeLabel(subscription.reminderDaysBefore)
            : null,
      ),
      _AttributeData(label: 'Anchor Date', value: anchorDate),
      _AttributeData(
        label: 'Monthly Equivalent',
        value: '$monthlyEquivalent / mo',
      ),
      _AttributeData(label: 'Yearly Equivalent', value: yearlyEquivalent),
      _AttributeData(label: 'Notes', value: subscription.notes ?? '—'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = wide ? 32.0 : 16.0;
        final availableWidth = constraints.maxWidth - horizontalPadding * 2;
        final contentWidth = availableWidth > 896 ? 896.0 : availableWidth;
        final columns = contentWidth >= 760
            ? 4
            : contentWidth >= 500
            ? 3
            : 2;
        const gap = 12.0;
        final cardWidth = (contentWidth - gap * (columns - 1)) / columns;
        // Six cards precede Notes, so in four columns Notes fills the two
        // free slots of the second row instead of starting a third.
        final freeSlots =
            (columns - (attributes.length - 1) % columns) % columns;
        final notesWidth = freeSlots == 0
            ? contentWidth
            : freeSlots * cardWidth + (freeSlots - 1) * gap;
        // Mockup: `gap-gutter-lg` between sections on the phone.
        final sectionGap = SizedBox(height: wide ? 24 : 16);

        return ListView(
          padding: EdgeInsets.fromLTRB(
            wide ? 32 : 16,
            wide ? 24 : 16,
            wide ? 32 : 16,
            40,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 896),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeroCard(
                      subscription: subscription,
                      price: price,
                      monthlyEquivalent: monthlyEquivalent,
                      yearlyEquivalent: yearlyEquivalent,
                      dueSoon: dueSoon,
                      wide: wide,
                    ),
                    sectionGap,
                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final attribute in attributes)
                          SizedBox(
                            width: attribute.label == 'Notes'
                                ? notesWidth
                                : cardWidth,
                            child: _AttributeCard(data: attribute, wide: wide),
                          ),
                      ],
                    ),
                    if (syncStatus.affectsSubscription(subscription.id)) ...[
                      sectionGap,
                      _ReminderSyncError(
                        message:
                            syncStatus.message ??
                            ReminderSyncStatus.defaultFailureMessage,
                        onRetry: onRetryReminders,
                      ),
                    ],
                    sectionGap,
                    _SubscriptionActions(subscription: subscription),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

String _ordinal(int day) {
  if (day % 100 >= 11 && day % 100 <= 13) return '${day}th';
  return switch (day % 10) {
    1 => '${day}st',
    2 => '${day}nd',
    3 => '${day}rd',
    _ => '${day}th',
  };
}

String _renewalCountdown(DateTime today, DateTime next) {
  final days = daysBetween(today, next);
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Due today';
  if (days == 1) return 'In 1 day';
  return 'In $days days';
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.subscription,
    required this.price,
    required this.monthlyEquivalent,
    required this.yearlyEquivalent,
    required this.dueSoon,
    required this.wide,
  });

  final Subscription subscription;
  final String price;
  final String monthlyEquivalent;
  final String yearlyEquivalent;
  final bool dueSoon;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    var category = subscription.category;
    if (category != null && category.isEmpty) category = null;
    final unitSuffix = subscription.billingCycle.shortLabel;

    final name = Text(
      subscription.name,
      key: const Key('subscription-detail-name'),
      // Mockup: headline-md (22px) on the phone, headline-lg (28px) on desktop.
      style: TextStyle(
        fontFamily: 'Jost',
        fontSize: wide ? 28 : 22,
        height: wide ? 34 / 28 : 28 / 22,
        fontWeight: FontWeight.w600,
        letterSpacing: wide ? -0.25 : 0,
        color: p.onSurface,
      ),
    );
    final pills = [
      StatusBadge(
        key: const Key('subscription-detail-status'),
        status: subscription.status.label,
      ),
      if (dueSoon) const DueSoonBadge(key: Key('subscription-detail-due-soon')),
    ];

    // Mockup: display-lg (32px on the phone) with the unit beside the price.
    final priceText = Text(
      price,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'Jost',
        fontSize: wide ? 44 : 32,
        height: wide ? 50 / 44 : 38 / 32,
        fontWeight: FontWeight.w600,
        letterSpacing: wide ? -0.5 : -0.25,
        color: p.onSurface,
      ).tabular,
    );
    // Mockup: `font-body text-body-md` on the phone, `text-title-md` on
    // desktop, both regular.
    final unitText = Text(
      '/ $unitSuffix',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'Instrument Sans',
        fontSize: wide ? 16 : 14,
        height: wide ? 22 / 16 : 20 / 14,
        fontWeight: FontWeight.w400,
        color: p.onSurfaceVariant,
      ),
    );
    final unit = Padding(
      padding: EdgeInsets.only(bottom: wide ? 6 : 4),
      child: unitText,
    );
    // On desktop the block is width-capped, so the price can give way.
    final priceLine = wide
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(child: priceText),
              const SizedBox(width: 6),
              unit,
            ],
          )
        : Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [priceText, unit],
          );
    final yearlyText = Text(
      '$yearlyEquivalent / yr',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall
          ?.copyWith(color: p.onSurfaceVariant)
          .tabular,
    );

    // Mockup: mobile stacks the name over a row of pills and the category;
    // desktop puts the pills beside the name and spells out the Billing Cycle.
    final identity = Row(
      children: [
        CalmAvatar(
          name: subscription.name,
          category: category,
          size: wide ? 64 : 48,
          radius: wide ? 24 : 16,
        ),
        SizedBox(width: wide ? 16 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (wide) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [name, ...pills],
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    ?category,
                    '${subscription.billingCycle.label} Billing Cycle',
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.onSurfaceVariant,
                  ),
                ),
              ] else ...[
                name,
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ...pills,
                    if (category != null)
                      Text(
                        category,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    // Mockup: mobile keeps the yearly equivalent on the price line, at the
    // far end; desktop stacks the equivalents under the price.
    final pricing = wide
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              priceLine,
              const SizedBox(height: 2),
              Text(
                '$monthlyEquivalent Monthly Equivalent · '
                '$yearlyEquivalent / yr',
                maxLines: 2,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: p.onSurfaceVariant)
                    .tabular,
              ),
            ],
          )
        : Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [priceLine, yearlyText],
          );

    return GlassCard(
      radius: 24,
      padding: EdgeInsets.all(wide ? 24 : 16),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Both blocks are flex, so neither can push the other past
                // the card: the price ellipsizes before the name collapses.
                Expanded(flex: 3, child: identity),
                const SizedBox(width: 16),
                Flexible(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: pricing,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                identity,
                const SizedBox(height: 12),
                Divider(color: p.outlineVariant.withValues(alpha: 0.4)),
                const SizedBox(height: 8),
                pricing,
              ],
            ),
    );
  }
}

class _AttributeData {
  const _AttributeData({
    required this.label,
    required this.value,
    this.caption,
    this.captionColor,
    this.compatibilityLabel,
  });

  final String label;
  final String value;
  final String? caption;
  final Color? captionColor;
  final String? compatibilityLabel;
}

class _AttributeCard extends StatelessWidget {
  const _AttributeCard({required this.data, required this.wide});

  final _AttributeData data;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    return GlassCard(
      // Mockup: `p-gutter-md rounded-lg` on the phone, `p-gutter-lg` on
      // desktop.
      radius: 16,
      padding: EdgeInsets.all(wide ? 16 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mockup label: `label-sm`.
          Text(
            data.label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: p.onSurfaceVariant,
            ),
          ),
          SizedBox(height: wide ? 6 : 4),
          // Mockup value: `font-title`, title-md on the phone and title-lg
          // on desktop. The compact lead time drops the trailing "renewal"
          // that the card label already supplies; keep the canonical phrase
          // in the text span (zero-size) so copy/semantics stay complete.
          Builder(
            builder: (context) {
              final valueStyle =
                  (wide
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.titleMedium)
                      ?.copyWith(color: p.onSurface);
              final compatibilityLabel = data.compatibilityLabel;
              final suffix =
                  compatibilityLabel != null &&
                      compatibilityLabel.startsWith(data.value)
                  ? compatibilityLabel.substring(data.value.length)
                  : '';
              return Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: data.value),
                    if (suffix.isNotEmpty)
                      TextSpan(
                        text: suffix,
                        style: const TextStyle(
                          fontSize: 0,
                          height: 0,
                          letterSpacing: 0,
                          color: Colors.transparent,
                        ),
                      ),
                  ],
                ),
                style: valueStyle,
              );
            },
          ),
          if (data.caption case final caption?) ...[
            const SizedBox(height: 4),
            Text(
              caption,
              style: theme.textTheme.bodySmall?.copyWith(
                color: data.captionColor ?? p.onSurfaceVariant,
              ),
            ),
          ],
        ],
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
    final p = context.calm;
    final theme = Theme.of(context);

    return Container(
      key: const Key('detail-reminder-sync-error'),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: p.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(AppIcons.errorOutline, color: p.onErrorContainer, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: p.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            key: const Key('detail-retry-reminders'),
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: p.onErrorContainer,
              minimumSize: const Size(48, 48),
              textStyle: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionActions extends ConsumerWidget {
  const _SubscriptionActions({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.calm;
    final theme = Theme.of(context);
    final isCanceled = subscription.status == SubscriptionStatus.canceled;
    final isActive = subscription.status == SubscriptionStatus.active;
    final isPaused = subscription.status == SubscriptionStatus.paused;

    Future<void> pause() => _runAction(context, () async {
      await ref.read(subscriptionRepositoryProvider).pause(subscription.id);
      await ref
          .read(reminderSyncControllerProvider)
          .sync(subscriptionId: subscription.id);
    });

    Future<void> resume() => _runAction(context, () async {
      await ref.read(subscriptionRepositoryProvider).resume(subscription.id);
      await ref
          .read(reminderSyncControllerProvider)
          .sync(subscriptionId: subscription.id);
    });

    void onStatusChanged(SubscriptionStatus next) {
      if (next == subscription.status) return;
      switch (next) {
        case SubscriptionStatus.active:
          if (isPaused) {
            resume();
          } else if (isCanceled) {
            context.push('/subscriptions/${subscription.id}/edit');
          }
        case SubscriptionStatus.paused:
          if (isActive) {
            pause();
          } else if (isCanceled) {
            context.push('/subscriptions/${subscription.id}/edit');
          }
        case SubscriptionStatus.canceled:
          _confirmCancel(context, ref);
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= 768;
    // Mockups: mobile shows a bare "Subscription status" card and a single
    // destructive pill; desktop explains the status rule and tucks Delete
    // into a tinted card.
    final deleteButton = FilledButton(
      key: const Key('delete-subscription-button'),
      onPressed: () => _confirmDelete(context, ref),
      style: FilledButton.styleFrom(
        backgroundColor: wide
            ? p.errorContainer
            : p.errorContainer.withValues(alpha: isDark ? 0.60 : 0.70),
        foregroundColor: p.onErrorContainer,
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: wide ? 8 : 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(wide ? 12 : 16),
        ),
        textStyle: TextStyle(
          fontFamily: 'Instrument Sans',
          fontSize: wide ? 12 : 14,
          height: wide ? 16 / 12 : 20 / 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(wide ? 'Delete' : 'Delete Subscription'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          radius: 24,
          // Mockup: `p-gutter-xl` on desktop.
          padding: EdgeInsets.all(wide ? 24 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                wide ? 'Status' : 'Subscription status',
                style:
                    (wide
                            ? theme.textTheme.titleLarge
                            : theme.textTheme.labelMedium)
                        ?.copyWith(color: p.onSurface),
              ),
              if (wide) ...[
                const SizedBox(height: 2),
                Text(
                  'Paused and Canceled Subscriptions are excluded from totals '
                  'and upcoming renewals.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: p.onSurfaceVariant,
                  ),
                ),
              ],
              SizedBox(height: wide ? 12 : 8),
              SegmentedToggle<SubscriptionStatus>(
                selected: subscription.status,
                onChanged: onStatusChanged,
                options: [
                  for (final status in SubscriptionStatus.values)
                    SegmentOption(value: status, label: status.label),
                ],
              ),
              if (isActive) ...[
                const SizedBox(height: 12),
                _ActionButton(
                  key: const Key('pause-subscription-button'),
                  icon: AppIcons.pause,
                  label: 'Pause Subscription',
                  onPressed: pause,
                ),
              ],
              if (isPaused) ...[
                const SizedBox(height: 12),
                _ActionButton(
                  key: const Key('resume-subscription-button'),
                  icon: AppIcons.playArrow,
                  label: 'Resume Subscription',
                  onPressed: resume,
                ),
              ],
              if (!isCanceled) ...[
                const SizedBox(height: 10),
                _ActionButton(
                  key: const Key('cancel-subscription-button'),
                  icon: AppIcons.block,
                  label: 'Mark canceled',
                  onPressed: () => _confirmCancel(context, ref),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (wide)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.errorContainer.withValues(alpha: isDark ? 0.30 : 0.45),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: p.errorContainer.withValues(alpha: isDark ? 0.60 : 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delete Subscription',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: p.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Permanently removes this Subscription and its '
                        'reminder. This cannot be undone.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.onErrorContainer.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                deleteButton,
              ],
            ),
          )
        else
          deleteButton,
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update the Subscription. Please try again.'),
        ),
      );
    }
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: p.onSurface,
        backgroundColor: p.glassLowFill.withValues(alpha: 0.55),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        tapTargetSize: MaterialTapTargetSize.padded,
        side: BorderSide(color: p.cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Instrument Sans',
          fontSize: 14,
          height: 20 / 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
