import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/core/widgets/loading_view.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/renewal_calculator.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_totals.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

const _heroForeground = Color(0xFFFFFFFF);
const _heroMuted = Color(0xFFA3FAEF);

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
      backgroundColor: Colors.transparent,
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
          today: dateOnly(today),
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

  String _money(int minorUnits) => formatMoney(
    minorUnits: minorUnits,
    currency: currency,
    localeName: localeName,
  );

  @override
  Widget build(BuildContext context) {
    if (subscriptions.isEmpty) {
      return _HomeEmpty(onAdd: () => context.push('/subscriptions/new'));
    }

    final active =
        subscriptions
            .where(
              (subscription) =>
                  subscription.status == SubscriptionStatus.active,
            )
            .toList()
          ..sort((left, right) {
            final leftDate = left.nextRenewalDate;
            final rightDate = right.nextRenewalDate;
            if (leftDate == null && rightDate == null) return 0;
            if (leftDate == null) return 1;
            if (rightDate == null) return -1;
            final byDate = leftDate.compareTo(rightDate);
            if (byDate != 0) return byDate;
            return left.name.toLowerCase().compareTo(right.name.toLowerCase());
          });
    final monthlyTotal = SubscriptionTotals.monthlyTotalMinor(active);
    final yearlyTotal = SubscriptionTotals.yearlyTotalMinor(active);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Window width, matching the shell's chrome switch: a content-width
        // decision left a 768–1032px window band rendering phone layout
        // under desktop chrome, with no Add affordance.
        final wide = MediaQuery.sizeOf(context).width >= 768;
        return SingleChildScrollView(
          padding: wide
              ? const EdgeInsets.fromLTRB(32, 24, 32, 40)
              : const EdgeInsets.fromLTRB(16, 16, 16, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1024),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide) ...[
                    AppPageHeader(
                      title: 'Home',
                      subtitle:
                          '${_longDate(today)} · '
                          'Base Currency ${currency.code} ${currency.symbol}',
                      addKey: const Key('home-add-button'),
                    ),
                    const SizedBox(height: 24),
                  ],
                  _SummarySection(
                    wide: wide,
                    currency: currency,
                    activeCount: active.length,
                    monthlyTotal: _money(monthlyTotal),
                    yearlyTotal: _money(yearlyTotal),
                    remaining: _RemainingSummary.compute(
                      active: active,
                      today: today,
                    ),
                    money: _money,
                    today: today,
                  ),
                  SizedBox(height: wide ? 24 : 16),
                  if (active.isEmpty)
                    _NoActiveSubscriptions(
                      onViewSubscriptions: () => context.go('/subscriptions'),
                    )
                  else ...[
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _LeftColumn(
                              subscription: active.first,
                              active: active,
                              today: today,
                              money: _money,
                              onView: () => context.push(
                                '/subscriptions/${active.first.id}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 7,
                            child: _UpcomingList(
                              active: active,
                              today: today,
                              money: _money,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _NextRenewalSection(
                        subscription: active.first,
                        today: today,
                        money: _money,
                        onView: () =>
                            context.push('/subscriptions/${active.first.id}'),
                      ),
                      const SizedBox(height: 16),
                      _UpcomingList(
                        active: active,
                        today: today,
                        money: _money,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

String _longDate(DateTime date) {
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return '${weekdays[date.weekday - 1]}, ${shortMonthNames[date.month - 1]} '
      '${date.day}, ${date.year}';
}

String _monthShort(int month) => shortMonthNames[month - 1];

String _renewalCountdown(DateTime today, DateTime next) {
  final days = daysBetween(today, next);
  if (days < 0) return 'Renewal overdue';
  if (days == 0) return 'Renews today';
  if (days == 1) return 'Renews tomorrow';
  return 'Renews in $days days';
}

/// Mockup phone wording beside the date: "Dec 27, 2026 · In 2 days".
String _renewalIn(DateTime today, DateTime next) {
  final days = daysBetween(today, next);
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Today';
  return 'In ${days == 1 ? '1 day' : '$days days'}';
}

class _RemainingSummary {
  const _RemainingSummary({
    required this.count,
    required this.amountMinor,
    required this.firstDate,
    required this.lastDate,
  });

  final int count;
  final int amountMinor;
  final DateTime? firstDate;
  final DateTime? lastDate;

  static _RemainingSummary compute({
    required List<Subscription> active,
    required DateTime today,
  }) {
    final endOfMonth = DateTime(today.year, today.month + 1, 0);
    final dates =
        active
            .map((subscription) => subscription.nextRenewalDate)
            .whereType<DateTime>()
            .map(dateOnly)
            .where((date) => !date.isBefore(today) && !date.isAfter(endOfMonth))
            .toList()
          ..sort();
    final matching = active.where((subscription) {
      final next = subscription.nextRenewalDate;
      if (next == null) return false;
      final date = dateOnly(next);
      return !date.isBefore(today) && !date.isAfter(endOfMonth);
    });
    return _RemainingSummary(
      count: matching.length,
      amountMinor: matching.fold<int>(
        0,
        (sum, subscription) => sum + subscription.priceMinor,
      ),
      firstDate: dates.isEmpty ? null : dates.first,
      lastDate: dates.isEmpty ? null : dates.last,
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({
    required this.wide,
    required this.currency,
    required this.activeCount,
    required this.monthlyTotal,
    required this.yearlyTotal,
    required this.remaining,
    required this.money,
    required this.today,
  });

  final bool wide;
  final Currency currency;
  final int activeCount;
  final String monthlyTotal;
  final String yearlyTotal;
  final _RemainingSummary remaining;
  final String Function(int) money;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final monthly = _MonthlyHeroCard(
      wide: wide,
      currency: currency,
      activeCount: activeCount,
      amount: monthlyTotal,
    );
    final yearly = _MetricCard(
      key: const Key('home-yearly-total'),
      label: 'Yearly Total',
      amount: yearlyTotal,
      caption: wide ? 'Normalized annual commitment' : null,
      icon: AppIcons.trendingUp,
      compact: !wide,
    );
    final remainingCard = _RemainingCard(
      remaining: remaining,
      money: money,
      today: today,
      compact: !wide,
    );

    if (wide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: monthly),
            const SizedBox(width: 16),
            Expanded(child: yearly),
            const SizedBox(width: 16),
            Expanded(child: remainingCard),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        monthly,
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: yearly),
              const SizedBox(width: 12),
              Expanded(child: remainingCard),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthlyHeroCard extends StatelessWidget {
  const _MonthlyHeroCard({
    required this.wide,
    required this.currency,
    required this.activeCount,
    required this.amount,
  });

  final bool wide;
  final Currency currency;
  final int activeCount;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      color: _heroMuted,
    );
    final captionStyle = TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      color: _heroMuted.withValues(alpha: 0.9),
    );
    return GlassCard(
      key: const Key('home-monthly-total'),
      style: GlassStyle.hero,
      // Mockup: `rounded-xl` on both layouts.
      radius: 24,
      padding: EdgeInsets.all(wide ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly Total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle,
                ),
              ),
              const SizedBox(width: 8),
              if (wide)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    currency.code,
                    style: CalmText.mono(
                      context,
                      color: _heroForeground,
                      fontSize: 11,
                    ),
                  ),
                )
              else
                Text('$activeCount active', style: labelStyle),
            ],
          ),
          SizedBox(height: wide ? 16 : 8),
          Builder(
            builder: (context) {
              // Use the mockup's display tokens (44/50 desktop, 32/38 phone).
              // A forced strut keeps fallback currency glyphs (e.g. ৳) from
              // stretching the line box past the intrinsic row height.
              final amountStyle =
                  (wide
                          ? theme.textTheme.displayLarge
                          : theme.textTheme.displayMedium)
                      ?.copyWith(color: _heroForeground)
                      .tabular;
              return FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  amount,
                  maxLines: 1,
                  style: amountStyle,
                  strutStyle: amountStyle == null
                      ? null
                      : StrutStyle.fromTextStyle(
                          amountStyle,
                          forceStrutHeight: true,
                        ),
                ),
              );
            },
          ),
          if (wide) ...[
            const SizedBox(height: 8),
            Text(
              'Across $activeCount active '
              '${activeCount == 1 ? 'subscription' : 'subscriptions'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: captionStyle,
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.amount,
    required this.icon,
    this.caption,
    this.compact = false,
    super.key,
  });

  final String label;
  final String amount;
  final IconData icon;
  final String? caption;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final amountText = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        amount,
        maxLines: 1,
        style: theme.textTheme.headlineMedium
            ?.copyWith(
              color: p.onSurface,
              fontWeight: FontWeight.w600,
              fontFamily: 'Jost',
              fontSize: compact ? 20 : 28,
              height: 1.1,
            )
            .tabular,
      ),
    );
    return GlassCard(
      // Mockup: `rounded-xl` on desktop, `rounded-lg` on the phone.
      radius: compact ? 16 : 24,
      padding: EdgeInsets.all(compact ? 12 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: p.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 11 : 12,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 18, color: p.primary),
            ],
          ),
          SizedBox(height: compact ? 8 : 16),
          amountText,
          if (!compact && caption != null) ...[
            const SizedBox(height: 8),
            Text(
              caption!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: p.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RemainingCard extends StatelessWidget {
  const _RemainingCard({
    required this.remaining,
    required this.money,
    required this.today,
    this.compact = false,
  });

  final _RemainingSummary remaining;
  final String Function(int) money;
  final DateTime today;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final month = remaining.firstDate?.month ?? today.month;
    // Mockup: "Remaining Dec" on the phone, "Remaining in Dec" on desktop.
    final label = compact
        ? 'Remaining ${_monthShort(month)}'
        : 'Remaining in ${_monthShort(month)}';
    final count = remaining.count;
    final subtitle = remaining.firstDate == null
        ? 'No renewals left this month'
        : '${_monthShort(remaining.firstDate!.month)} '
              '${remaining.firstDate!.day} – '
              '${_monthShort(remaining.lastDate!.month)} '
              '${remaining.lastDate!.day}, ${remaining.lastDate!.year}';
    return GlassCard(
      key: const Key('home-remaining-total'),
      radius: compact ? 16 : 24,
      padding: EdgeInsets.all(compact ? 12 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: p.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 11 : 12,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              CalmPill(
                label: '$count left',
                background: p.tertiaryContainer,
                foreground: p.onTertiaryContainer,
                fontSize: compact ? 10 : 11,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              money(remaining.amountMinor),
              maxLines: 1,
              // Mockup: the phone amount is in the primary colour.
              style: theme.textTheme.headlineMedium
                  ?.copyWith(
                    color: compact ? p.primary : p.onSurface,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Jost',
                    fontSize: compact ? 20 : 28,
                    height: 1.1,
                  )
                  .tabular,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 8),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: p.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LeftColumn extends StatelessWidget {
  const _LeftColumn({
    required this.subscription,
    required this.active,
    required this.today,
    required this.money,
    required this.onView,
  });

  final Subscription subscription;
  final List<Subscription> active;
  final DateTime today;
  final String Function(int) money;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NextRenewalSection(
          subscription: subscription,
          today: today,
          money: money,
          onView: onView,
        ),
        const SizedBox(height: 20),
        _CategoryBreakdown(active: active, money: money),
      ],
    );
  }
}

class _NextRenewalSection extends StatelessWidget {
  const _NextRenewalSection({
    required this.subscription,
    required this.today,
    required this.money,
    required this.onView,
  });

  final Subscription subscription;
  final DateTime today;
  final String Function(int) money;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final dueSoon = RenewalCalculator.isDueSoon(
      subscription: subscription,
      today: today,
    );
    final next = subscription.nextRenewalDate;
    final nextLabel = next == null ? '—' : shortDate(dateOnly(next));
    final reminderLabel = !subscription.reminderEnabled
        ? 'Off'
        : subscription.reminderDaysBefore == 0
        ? 'On the renewal day'
        : '${subscription.reminderDaysBefore} '
              '${subscription.reminderDaysBefore == 1 ? 'day' : 'days'} '
              'before';
    final cycleLine = [
      if (subscription.category != null && subscription.category!.isNotEmpty)
        subscription.category!,
      subscription.billingCycle.label,
    ].join(' · ');
    final wide = MediaQuery.sizeOf(context).width >= 768;

    // Mockup: `font-title` headings — title-md on the phone, title-lg on
    // desktop; only the desktop chip-with-icon leads with a glyph.
    final header = Row(
      children: [
        Expanded(
          child: Text(
            'Next renewal',
            style:
                (wide
                        ? theme.textTheme.titleLarge
                        : theme.textTheme.titleMedium)
                    ?.copyWith(color: p.onSurface),
          ),
        ),
        if (dueSoon)
          CalmPill(
            key: const Key('home-next-renewal-due-soon'),
            label: 'Due Soon',
            icon: wide ? AppIcons.notificationsActive : null,
            background: p.tertiaryContainer,
            foreground: p.onTertiaryContainer,
          ),
      ],
    );

    if (!wide) {
      // Mockup: a compact row that opens the Subscription.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: 8),
          GlassCard(
            key: const Key('home-next-renewal'),
            radius: 24,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: onView,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Row(
                      children: [
                        CalmAvatar(
                          name: subscription.name,
                          category: subscription.category,
                          size: 44,
                          radius: 12,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subscription.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: p.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                next == null
                                    ? 'No Next Renewal Date'
                                    : '${shortDate(dateOnly(next))} · '
                                          '${_renewalIn(today, next)}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: p.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Mockup price: `font-title text-title-lg`. Capped
                        // so large prices ellipsize at the row edge.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * 0.45,
                          ),
                          child: Text(
                            money(subscription.priceMinor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(color: p.onSurface)
                                .tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 10),
        GlassCard(
          key: const Key('home-next-renewal'),
          radius: 24,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mockup: a 48px `rounded-lg` avatar on desktop.
                    CalmAvatar(
                      name: subscription.name,
                      category: subscription.category,
                      size: 48,
                      radius: 16,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subscription.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            // Mockup: `font-title text-title-lg`.
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: p.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cycleLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Capped so a long price ellipsizes at the row edge.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.45,
                      ),
                      child: Text(
                        money(subscription.priceMinor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.headlineMedium
                            ?.copyWith(color: p.onSurface)
                            .tabular,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassInset(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Next Renewal Date',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            nextLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: p.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reminder',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            reminderLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: p.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Text(
                    next == null
                        ? 'No upcoming renewal'
                        : _renewalCountdown(today, next),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.onSurfaceVariant,
                    ),
                  ),
                  CalmSecondaryButton(
                    key: const Key('home-next-renewal-view'),
                    label: 'View subscription',
                    onPressed: onView,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpcomingList extends StatelessWidget {
  const _UpcomingList({
    required this.active,
    required this.today,
    required this.money,
  });

  final List<Subscription> active;
  final DateTime today;
  final String Function(int) money;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Upcoming renewals',
                // Mockup: `font-title text-title-lg`.
                style: theme.textTheme.titleLarge?.copyWith(color: p.onSurface),
              ),
            ),
            TextButton(
              key: const Key('home-view-all-subscriptions'),
              onPressed: () => context.go('/subscriptions'),
              style: TextButton.styleFrom(
                foregroundColor: p.primary,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(
                  fontFamily: 'Instrument Sans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // Mockup: "View all" on the phone, "View all (8)" on desktop.
              child: Text(
                MediaQuery.sizeOf(context).width >= 768
                    ? 'View all (${active.length})'
                    : 'View all',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Column(
          key: const Key('home-upcoming-list'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final subscription in active.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _UpcomingSubscriptionCard(
                  key: Key('home-upcoming-${subscription.id}'),
                  subscription: subscription,
                  today: today,
                  price: money(subscription.priceMinor),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _UpcomingSubscriptionCard extends StatelessWidget {
  const _UpcomingSubscriptionCard({
    required this.subscription,
    required this.today,
    required this.price,
    super.key,
  });

  final Subscription subscription;
  final DateTime today;
  final String price;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final dueSoon = RenewalCalculator.isDueSoon(
      subscription: subscription,
      today: today,
    );
    final next = subscription.nextRenewalDate;
    final nextLabel = next == null ? '—' : shortDate(dateOnly(next));
    return GlassCard(
      style: GlassStyle.low,
      radius: 14,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => context.push('/subscriptions/${subscription.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CalmAvatar(
                  name: subscription.name,
                  category: subscription.category,
                  size: 40,
                  radius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Mockup: `font-title text-title-md`.
                          Text(
                            subscription.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: p.onSurface,
                            ),
                          ),
                          if (dueSoon) const DueSoonBadge(),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$nextLabel · ${subscription.billingCycle.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // A fixed cap ellipsizes real prices like CHF 1,299.00 at
                // default scale; shrink-to-fit keeps every digit legible.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      price,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: p.onSurface)
                          .tabular,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.active, required this.money});

  final List<Subscription> active;
  final String Function(int) money;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final buckets = <String, ({int count, int monthlyMinor})>{};
    var totalMonthly = 0;
    for (final subscription in active) {
      final category = (subscription.category ?? '').trim();
      final label = category.isEmpty ? 'Uncategorized' : category;
      final monthly = SubscriptionTotals.monthlyEquivalentMinor(subscription);
      totalMonthly += monthly;
      final current = buckets[label];
      buckets[label] = (
        count: (current?.count ?? 0) + 1,
        monthlyMinor: (current?.monthlyMinor ?? 0) + monthly,
      );
    }
    final entries = buckets.entries.toList()
      ..sort(
        (left, right) =>
            right.value.monthlyMinor.compareTo(left.value.monthlyMinor),
      );
    final colors = [p.primary, p.secondary, p.tertiary, p.primaryContainer];

    return GlassCard(
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                'By category',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: p.onSurface,
                ),
              ),
              Text(
                'Monthly Equivalent',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: p.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Text(
              'Add a category to see your spending split.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: p.onSurfaceVariant,
              ),
            )
          else
            for (var index = 0; index < entries.take(4).length; index++) ...[
              if (index > 0) const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) => Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${entries[index].key} (${entries[index].value.count})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: p.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.45,
                      ),
                      child: Text(
                        money(entries[index].value.monthlyMinor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(
                              color: p.onSurface,
                              fontWeight: FontWeight.w600,
                            )
                            .tabular,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 8,
                  color: p.surfaceContainer.withValues(alpha: 0.8),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: totalMonthly <= 0
                        ? 0
                        : (entries[index].value.monthlyMinor / totalMonthly)
                              .clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _HomeEmpty extends StatelessWidget {
  const _HomeEmpty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 768;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        wide ? 32 : 16,
        wide ? 24 : 16,
        wide ? 32 : 16,
        112,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1024),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                AppPageHeader(
                  title: 'Home',
                  subtitle: 'Your local Subscription ledger',
                  addKey: const Key('home-add-button'),
                ),
              if (wide) const SizedBox(height: 24),
              GlassCard(
                radius: 24,
                padding: const EdgeInsets.all(28),
                child: Column(
                  key: const Key('home-empty-state'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: p.secondaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        AppIcons.layers,
                        size: 32,
                        color: p.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Subscriptions yet',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: p.onSurface,
                        fontFamily: 'Jost',
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your first Subscription to see your Monthly '
                      'Total, Yearly Total, and upcoming renewals here.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: p.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalmPrimaryButton(
                      key: const Key('home-add-subscription-button'),
                      label: 'Add Subscription',
                      icon: AppIcons.add,
                      onPressed: onAdd,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoActiveSubscriptions extends StatelessWidget {
  const _NoActiveSubscriptions({required this.onViewSubscriptions});

  final VoidCallback onViewSubscriptions;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    return GlassCard(
      key: const Key('home-no-active-state'),
      radius: 16,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No Active Subscriptions',
            style: theme.textTheme.titleMedium?.copyWith(
              color: p.onSurface,
              fontFamily: 'Jost',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Paused and Canceled Subscriptions are excluded from totals and '
            'upcoming renewals.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: p.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          CalmSecondaryButton(
            key: const Key('home-view-subscriptions-button'),
            label: 'View Subscriptions',
            onPressed: onViewSubscriptions,
          ),
        ],
      ),
    );
  }
}
