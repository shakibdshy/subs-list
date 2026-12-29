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

enum _CalendarMode { total, remaining }

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime? _displayedMonth;
  int? _selectedDay;
  _CalendarMode _mode = _CalendarMode.total;

  DateTime _resolveMonth(DateTime today) {
    final current = _displayedMonth;
    if (current != null) return current;
    return DateTime(today.year, today.month);
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);
    final currency = ref.watch(baseCurrencyProvider);
    final localeName = ref.watch(deviceLocaleNameProvider);
    final today = dateOnly(ref.watch(currentDateProvider));
    final month = _resolveMonth(today);

    return Scaffold(
      key: const Key('calendar-screen'),
      backgroundColor: Colors.transparent,
      body: subscriptionsAsync.when(
        loading: () => const LoadingView(label: 'Loading Calendar'),
        error: (error, stackTrace) => Center(
          child: LoadErrorView(
            title: "Subs List couldn't load your Subscriptions.",
            onRetry: () => retrySubscriptionData(ref),
          ),
        ),
        data: (subscriptions) {
          final active = subscriptions
              .where(
                (subscription) =>
                    subscription.status == SubscriptionStatus.active &&
                    subscription.nextRenewalDate != null,
              )
              .toList();
          return _CalendarContent(
            subscriptions: subscriptions,
            active: active,
            currency: currency,
            localeName: localeName,
            today: today,
            month: month,
            selectedDay: _selectedDay,
            mode: _mode,
            onPreviousMonth: () => _shiftMonth(-1, today),
            onNextMonth: () => _shiftMonth(1, today),
            onSelectDay: (day) => setState(() => _selectedDay = day),
            onModeChanged: (mode) => setState(() => _mode = mode),
            onAdd: () => context.push('/subscriptions/new'),
            onOpenSubscription: (subscription) =>
                context.push('/subscriptions/${subscription.id}'),
          );
        },
      ),
    );
  }

  void _shiftMonth(int delta, DateTime today) {
    final current = _resolveMonth(today);
    setState(() {
      _displayedMonth = DateTime(current.year, current.month + delta);
      _selectedDay = null;
    });
  }
}

class _CalendarContent extends StatelessWidget {
  const _CalendarContent({
    required this.subscriptions,
    required this.active,
    required this.currency,
    required this.localeName,
    required this.today,
    required this.month,
    required this.selectedDay,
    required this.mode,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDay,
    required this.onModeChanged,
    required this.onAdd,
    required this.onOpenSubscription,
  });

  final List<Subscription> subscriptions;
  final List<Subscription> active;
  final Currency currency;
  final String localeName;
  final DateTime today;
  final DateTime month;
  final int? selectedDay;
  final _CalendarMode mode;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<int> onSelectDay;
  final ValueChanged<_CalendarMode> onModeChanged;
  final VoidCallback onAdd;
  final ValueChanged<Subscription> onOpenSubscription;

  bool _sameMonth(DateTime date) =>
      date.year == month.year && date.month == month.month;

  int _daysInMonth(DateTime date) => DateTime(date.year, date.month + 1, 0).day;

  DateTime _dateForDay(int day) => DateTime(month.year, month.month, day);

  List<Subscription> _renewalsOn(int day) {
    final date = _dateForDay(day);
    return active
        .where(
          (subscription) => dateOnly(subscription.nextRenewalDate!) == date,
        )
        .toList();
  }

  int get _defaultSelectedDay {
    final upcoming =
        active
            .where(
              (subscription) =>
                  _sameMonth(subscription.nextRenewalDate!) &&
                  !dateOnly(subscription.nextRenewalDate!).isBefore(today),
            )
            .map((subscription) => subscription.nextRenewalDate!.day)
            .toList()
          ..sort();
    if (upcoming.isNotEmpty) return upcoming.first;
    final isCurrentMonth = _sameMonth(today);
    return isCurrentMonth ? today.day : 1;
  }

  String _money(int minorUnits) => formatMoney(
    minorUnits: minorUnits,
    currency: currency,
    localeName: localeName,
  );

  @override
  Widget build(BuildContext context) {
    if (subscriptions.isEmpty) {
      return _CalendarEmptyState(onAdd: onAdd);
    }

    final wide = MediaQuery.sizeOf(context).width >= 768;
    final localizations = MaterialLocalizations.of(context);
    final monthTitle = localizations.formatMonthYear(month);
    final daysInMonth = _daysInMonth(month);

    final monthRenewals = active
        .where((subscription) => _sameMonth(subscription.nextRenewalDate!))
        .toList();
    final remainingRenewals =
        monthRenewals
            .where(
              (subscription) =>
                  !dateOnly(subscription.nextRenewalDate!).isBefore(today),
            )
            .map((subscription) => subscription)
            .toList()
          ..sort(
            (left, right) =>
                left.nextRenewalDate!.compareTo(right.nextRenewalDate!),
          );
    final totalMinor = SubscriptionTotals.monthlyTotalMinor(active);
    final remainingMinor = remainingRenewals.fold<int>(
      0,
      (sum, subscription) => sum + subscription.priceMinor,
    );
    final amountMinor = mode == _CalendarMode.total
        ? totalMinor
        : remainingMinor;
    final selected = selectedDay ?? _defaultSelectedDay;

    final monthCard = _MonthSummaryCard(
      monthTitle: monthTitle,
      summary:
          '${monthRenewals.length} '
          '${monthRenewals.length == 1 ? 'renewal' : 'renewals'} this month · '
          '${remainingRenewals.length} remaining',
      amount: _money(amountMinor),
      mode: mode,
      wide: wide,
      onPreviousMonth: onPreviousMonth,
      onNextMonth: onNextMonth,
      onModeChanged: onModeChanged,
    );

    final gridCard = _CalendarGridCard(
      month: month,
      monthTitle: monthTitle,
      daysInMonth: daysInMonth,
      wide: wide,
      today: today,
      selectedDay: selected,
      renewalsOn: _renewalsOn,
      isDueSoon: (subscription) =>
          RenewalCalculator.isDueSoon(subscription: subscription, today: today),
      onSelectDay: onSelectDay,
    );

    final dayPanel = _SelectedDayPanel(
      date: _dateForDay(selected),
      renewals: _renewalsOn(selected),
      currency: currency,
      localeName: localeName,
      today: today,
      isWide: wide,
      onOpenSubscription: onOpenSubscription,
    );

    final padding = wide
        ? const EdgeInsets.fromLTRB(32, 24, 32, 40)
        : const EdgeInsets.fromLTRB(16, 16, 16, 112);
    final gap = wide ? 24.0 : 16.0;

    return ListView(
      padding: padding,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  AppPageHeader(
                    title: 'Calendar',
                    subtitle: '$monthTitle · Renewal schedule',
                    addKey: const Key('calendar-add-button'),
                  ),
                if (wide) SizedBox(height: gap),
                monthCard,
                SizedBox(height: gap),
                if (wide)
                  // The side-by-side split needs ~720px of content; in the
                  // 768–1100px window band the panel stacks under the grid
                  // instead of starving.
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final sideBySide = constraints.maxWidth >= 720;
                      return sideBySide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 675, child: gridCard),
                                SizedBox(width: gap),
                                Expanded(flex: 325, child: dayPanel),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                gridCard,
                                SizedBox(height: gap),
                                dayPanel,
                              ],
                            );
                    },
                  )
                else ...[
                  gridCard,
                  SizedBox(height: gap),
                  dayPanel,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthSummaryCard extends StatelessWidget {
  const _MonthSummaryCard({
    required this.monthTitle,
    required this.summary,
    required this.amount,
    required this.mode,
    required this.wide,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onModeChanged,
  });

  final String monthTitle;
  final String summary;
  final String amount;
  final _CalendarMode mode;
  final bool wide;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<_CalendarMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    // Mockup: a muted circle (36px, 32px on mobile) without a rim.
    final navFill = context.insetFill(light: 0.80, dark: 0.70);

    Widget navButton(
      Key key,
      IconData icon,
      String tooltip,
      VoidCallback onPressed, {
      required double iconSize,
      required double visualSize,
    }) {
      return CalmCircleIconButton(
        key: key,
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        iconSize: iconSize,
        visualSize: visualSize,
        background: navFill,
        foreground: p.onSurfaceVariant,
        borderColor: Colors.transparent,
      );
    }

    final monthNav = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        navButton(
          const Key('calendar-prev-month'),
          AppIcons.chevronLeft,
          'Previous month',
          onPreviousMonth,
          iconSize: 20,
          visualSize: 36,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: wide
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Text(
                monthTitle,
                textAlign: wide ? TextAlign.start : TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(color: p.onSurface),
              ),
              Text(
                summary,
                textAlign: wide ? TextAlign.start : TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: p.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        navButton(
          const Key('calendar-next-month'),
          AppIcons.chevronRight,
          'Next month',
          onNextMonth,
          iconSize: 20,
          visualSize: 36,
        ),
      ],
    );

    final modeToggle = _ModeToggle(
      mode: mode,
      onChanged: onModeChanged,
      wide: wide,
    );
    final amountText = Text(
      amount,
      key: const Key('calendar-amount'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.headlineMedium
          ?.copyWith(
            color: p.primary,
            fontFamily: 'Jost',
            fontWeight: FontWeight.w600,
            fontSize: wide ? 28 : 22,
          )
          .tabular,
    );

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: wide
          // Wrap keeps the desktop summary on one line where it fits and
          // lets it flow instead of overflowing in the 768–1100px band.
          ? Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [monthNav, modeToggle, amountText],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    navButton(
                      const Key('calendar-prev-month'),
                      AppIcons.chevronLeft,
                      'Previous month',
                      onPreviousMonth,
                      iconSize: 18,
                      visualSize: 32,
                    ),
                    Expanded(
                      child: Text(
                        monthTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: p.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    navButton(
                      const Key('calendar-next-month'),
                      AppIcons.chevronRight,
                      'Next month',
                      onNextMonth,
                      iconSize: 18,
                      visualSize: 32,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [modeToggle, amountText],
                ),
              ],
            ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.mode,
    required this.onChanged,
    required this.wide,
  });

  final _CalendarMode mode;
  final ValueChanged<_CalendarMode> onChanged;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.insetFill(light: 0.80, dark: 0.70),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.whiteRim(light: 0.50, dark: 0.10)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          Widget button({
            required Key key,
            required String label,
            required bool selected,
            required _CalendarMode value,
          }) {
            return _ModeButton(
              key: key,
              label: label,
              selected: selected,
              onTap: () => onChanged(value),
              wide: wide,
            );
          }

          final total = button(
            key: const Key('calendar-mode-total'),
            label: 'Monthly Total',
            selected: mode == _CalendarMode.total,
            value: _CalendarMode.total,
          );
          final remaining = button(
            key: const Key('calendar-mode-remaining'),
            label: 'Remaining',
            selected: mode == _CalendarMode.remaining,
            value: _CalendarMode.remaining,
          );

          if (!constraints.hasBoundedWidth) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [total, remaining],
            );
          }

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: total),
              Flexible(child: remaining),
            ],
          );
        },
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.wide,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOut,
              margin: const EdgeInsets.all(4),
              height: 40,
              // Mockup: label-md on desktop, label-sm on mobile.
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 16 : 12,
                vertical: wide ? 6 : 4,
              ),
              decoration: BoxDecoration(
                color: selected ? p.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 12,
                    height: wide ? 16 / 12 : 14 / 12,
                    fontWeight: wide ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: wide ? 0.2 : 0.3,
                    color: selected ? p.onPrimary : p.onSurfaceVariant,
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

class _CalendarGridCard extends StatelessWidget {
  const _CalendarGridCard({
    required this.month,
    required this.monthTitle,
    required this.daysInMonth,
    required this.wide,
    required this.today,
    required this.selectedDay,
    required this.renewalsOn,
    required this.isDueSoon,
    required this.onSelectDay,
  });

  final DateTime month;
  final String monthTitle;
  final int daysInMonth;
  final bool wide;
  final DateTime today;
  final int selectedDay;
  final List<Subscription> Function(int day) renewalsOn;
  final bool Function(Subscription subscription) isDueSoon;
  final ValueChanged<int> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final weekdayLabels = wide
        ? const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
        : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final leading = DateTime(month.year, month.month, 1).weekday % 7;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    // The mockup's 4px gaps leave 390px cells under the 48dp tap target,
    // so the phone grid tightens to 2px gaps inside a near-full-bleed card.
    final gridGap = wide ? 8.0 : 2.0;
    final cellRadius = wide ? 12.0 : 6.0;

    List<Widget> withGaps(List<Widget> cells) {
      return [
        for (var index = 0; index < cells.length; index++) ...[
          if (index > 0) SizedBox(width: gridGap),
          cells[index],
        ],
      ];
    }

    return Semantics(
      label: '$monthTitle calendar',
      container: true,
      child: GlassCard(
        radius: 24,
        padding: wide
            ? const EdgeInsets.all(16)
            : const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: withGaps([
                for (final label in weekdayLabels)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        // Mockup: label-md on desktop, label-sm on mobile.
                        style:
                            (wide
                                    ? theme.textTheme.labelMedium
                                    : theme.textTheme.labelSmall)
                                ?.copyWith(color: p.onSurfaceVariant),
                      ),
                    ),
                  ),
              ]),
            ),
            SizedBox(height: wide ? 12 : 8),
            for (var rowStart = 0; rowStart < totalCells; rowStart += 7)
              Padding(
                padding: EdgeInsets.only(
                  bottom: rowStart + 7 < totalCells ? gridGap : 0,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: withGaps([
                      for (var column = 0; column < 7; column++)
                        Expanded(
                          child: _buildCell(
                            context,
                            rowStart + column,
                            leading,
                            localizations,
                            cellRadius,
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    int index,
    int leading,
    MaterialLocalizations localizations,
    double cellRadius,
  ) {
    final p = context.calm;
    final theme = Theme.of(context);
    final day = index - leading + 1;
    final minCellHeight = wide ? 80.0 : 48.0;
    if (day < 1 || day > daysInMonth) {
      return Container(
        constraints: BoxConstraints(minHeight: minCellHeight),
        decoration: BoxDecoration(
          color: context.insetFill(light: 0.40, dark: 0.30),
          borderRadius: BorderRadius.circular(cellRadius),
        ),
      );
    }

    final date = DateTime(month.year, month.month, day);
    final renewals = renewalsOn(day);
    final isToday = date == today;
    final isSelected = day == selectedDay;
    final dueSoon = renewals.any(isDueSoon);

    Color fill;
    Color borderColor;
    double borderWidth = 1;
    if (isToday) {
      fill = p.secondaryContainer.withValues(alpha: 0.85);
      borderColor = p.primary;
      borderWidth = 2;
    } else if (dueSoon) {
      fill = p.tertiaryContainer.withValues(alpha: 0.85);
      borderColor = p.tertiary;
      borderWidth = isSelected ? 2 : 1;
    } else if (isSelected) {
      fill = p.secondaryContainer.withValues(alpha: 0.75);
      borderColor = p.primary;
      borderWidth = 2;
    } else {
      fill = context.insetFill(
        light: renewals.isNotEmpty ? 0.75 : 0.65,
        dark: renewals.isNotEmpty ? 0.60 : 0.50,
      );
      // Mockup: renewal days get a faint rim on desktop only.
      borderColor = renewals.isNotEmpty && wide
          ? context.whiteRim(light: 0.40, dark: 0.10)
          : Colors.transparent;
    }

    final dayColor = isToday
        ? p.primary
        : dueSoon
        ? p.onTertiaryContainer
        : renewals.isNotEmpty
        ? p.onSurface
        : p.onSurfaceVariant;

    final dateLabel = localizations.formatFullDate(date);
    final semanticParts = <String>[
      dateLabel,
      if (isToday) 'Today',
      if (renewals.isNotEmpty)
        '${renewals.length} ${renewals.length == 1 ? 'renewal' : 'renewals'}',
      if (dueSoon) 'Due soon',
    ];

    final badgeSize = wide ? 24.0 : 16.0;

    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticParts.join(', '),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('calendar-day-$day'),
          borderRadius: BorderRadius.circular(cellRadius),
          onTap: () => onSelectDay(day),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minCellHeight),
            child: Ink(
              padding: EdgeInsets.all(wide ? 8 : 4),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(cellRadius),
                border: Border.all(color: borderColor, width: borderWidth),
              ),
              child: Column(
                crossAxisAlignment: wide
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    maxLines: 1,
                    textAlign: wide ? TextAlign.start : TextAlign.center,
                    style:
                        (wide
                                ? theme.textTheme.labelMedium
                                : theme.textTheme.labelSmall)
                            ?.copyWith(color: dayColor),
                  ),
                  const Spacer(),
                  if (renewals.isNotEmpty)
                    Wrap(
                      spacing: 2,
                      runSpacing: 2,
                      children: [
                        for (final subscription in renewals.take(2))
                          CalmAvatar(
                            name: subscription.name,
                            category: subscription.category,
                            size: badgeSize,
                            radius: badgeSize / 2,
                          ),
                        if (renewals.length > 2)
                          Container(
                            width: badgeSize,
                            height: badgeSize,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.surfaceContainerHighest,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '+${renewals.length - 2}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                height: 1,
                                color: p.onSurface,
                              ),
                            ),
                          ),
                      ],
                    ),
                  if (isToday && wide)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        'Today',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: p.onSecondaryContainer,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          height: 14 / 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedDayPanel extends StatelessWidget {
  const _SelectedDayPanel({
    required this.date,
    required this.renewals,
    required this.currency,
    required this.localeName,
    required this.today,
    required this.isWide,
    required this.onOpenSubscription,
  });

  final DateTime date;
  final List<Subscription> renewals;
  final Currency currency;
  final String localeName;
  final DateTime today;
  final bool isWide;
  final ValueChanged<Subscription> onOpenSubscription;

  String _money(int minorUnits) => formatMoney(
    minorUnits: minorUnits,
    currency: currency,
    localeName: localeName,
  );

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final dueSoon = renewals.any(
      (subscription) =>
          RenewalCalculator.isDueSoon(subscription: subscription, today: today),
    );
    final dayTotal = renewals.fold<int>(
      0,
      (sum, subscription) => sum + subscription.priceMinor,
    );
    final countLabel = renewals.isEmpty
        ? 'No renewals scheduled'
        : '${renewals.length} '
              '${renewals.length == 1 ? 'renewal scheduled' : 'renewals scheduled'}';

    final titleStyle =
        (isWide ? theme.textTheme.titleLarge : theme.textTheme.titleMedium)
            ?.copyWith(color: p.onSurface, fontWeight: FontWeight.w600);

    final header = Row(
      crossAxisAlignment: isWide
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localizations.formatShortDate(date),
                key: const Key('calendar-day-title'),
                style: titleStyle,
              ),
              if (isWide) ...[
                const SizedBox(height: 2),
                Text(
                  countLabel,
                  key: const Key('calendar-day-subtitle'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: p.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (dueSoon) ...[
          const SizedBox(width: 8),
          CalmPill(
            key: const Key('calendar-day-due-soon'),
            label: 'Due soon',
            background: p.tertiaryContainer,
            foreground: p.onTertiaryContainer,
          ),
        ],
      ],
    );

    return Semantics(
      label: 'Selected day',
      container: true,
      child: GlassCard(
        key: const Key('calendar-selected-day'),
        radius: 24,
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isWide)
              Container(
                padding: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: p.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: header,
              )
            else
              header,
            SizedBox(height: isWide ? 16 : 12),
            if (renewals.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Tap a day to see its renewals.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var index = 0; index < renewals.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: index == renewals.length - 1
                        ? 0
                        : (isWide ? 12 : 8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: Key('calendar-day-item-${renewals[index].id}'),
                      borderRadius: BorderRadius.circular(isWide ? 16 : 12),
                      onTap: () => onOpenSubscription(renewals[index]),
                      child: Ink(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 12 : 0,
                          vertical: isWide ? 12 : 4,
                        ),
                        decoration: isWide
                            ? BoxDecoration(
                                color: context.insetFill(
                                  light: 0.75,
                                  dark: 0.60,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: context.whiteRim(
                                    light: 0.40,
                                    dark: 0.10,
                                  ),
                                ),
                              )
                            : null,
                        child: LayoutBuilder(
                          builder: (context, constraints) => Row(
                            children: [
                              CalmAvatar(
                                name: renewals[index].name,
                                category: renewals[index].category,
                                size: 40,
                                radius: 12,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      renewals[index].name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(color: p.onSurface),
                                    ),
                                    Text(
                                      [
                                        renewals[index].billingCycle.label,
                                        if (renewals[index].category != null)
                                          renewals[index].category!,
                                      ].join(' · '),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: p.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth * 0.45,
                                ),
                                child: Text(
                                  _money(renewals[index].priceMinor),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.titleMedium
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
            if (isWide) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: p.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Day Total',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: p.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth * 0.5,
                        ),
                        child: Text(
                          _money(dayTotal),
                          key: const Key('calendar-day-total'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(
                                color: p.primary,
                                fontFamily: 'Jost',
                                fontWeight: FontWeight.w600,
                                fontSize: 22,
                              )
                              .tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CalendarEmptyState extends StatelessWidget {
  const _CalendarEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.calm;
    final wide = MediaQuery.sizeOf(context).width >= 768;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        wide ? 32 : 16,
        wide ? 24 : 16,
        wide ? 32 : 16,
        112,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Column(
              key: const Key('calendar-empty-state'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  AppPageHeader(
                    title: 'Calendar',
                    subtitle: 'Renewal schedule',
                    addKey: const Key('calendar-add-button'),
                  ),
                if (wide) const SizedBox(height: 24),
                GlassCard(
                  radius: 24,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(AppIcons.calendarMonth, size: 48, color: p.primary),
                      const SizedBox(height: 16),
                      Text(
                        'No Subscriptions yet',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add your first Subscription to see your renewal '
                        'schedule on the calendar.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: p.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      CalmPrimaryButton(
                        key: const Key('calendar-add-subscription-button'),
                        label: 'Add subscription',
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
      ],
    );
  }
}
