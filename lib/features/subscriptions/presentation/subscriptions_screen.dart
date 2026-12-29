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
import 'package:subs_list/features/subscriptions/domain/subscription_validation.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

enum _SubscriptionSort { nextRenewalDate, name, monthlyEquivalent }

extension on _SubscriptionSort {
  /// Menu item text.
  String get label => switch (this) {
    _SubscriptionSort.nextRenewalDate => 'Next Renewal Date',
    _SubscriptionSort.name => 'Name',
    _SubscriptionSort.monthlyEquivalent => 'Monthly Equivalent',
  };

  /// Closed-select text. Mockup: "Sort: Next renewal date". The hints state
  /// each order's direction where the control is wide enough to hold them.
  String selectLabel({required bool hints}) => switch (this) {
    _SubscriptionSort.nextRenewalDate => 'Sort: Next Renewal Date',
    _SubscriptionSort.name => hints ? 'Sort: Name (A–Z)' : 'Sort: Name',
    _SubscriptionSort.monthlyEquivalent =>
      hints
          ? 'Sort: Monthly Equivalent (high–low)'
          : 'Sort: Monthly Equivalent',
  };
}

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  final _searchController = TextEditingController();
  SubscriptionStatus? _statusFilter;
  String? _categoryFilter;
  _SubscriptionSort _sort = _SubscriptionSort.nextRenewalDate;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);
    final currency = ref.watch(baseCurrencyProvider);
    final localeName = ref.watch(deviceLocaleNameProvider);
    final today = ref.watch(currentDateProvider);
    final wide = MediaQuery.sizeOf(context).width >= 768;

    return Scaffold(
      key: const Key('subscriptions-screen'),
      backgroundColor: Colors.transparent,
      body: subscriptionsAsync.when(
        loading: () => const LoadingView(label: 'Loading Subscriptions'),
        error: (error, stackTrace) => Center(
          child: LoadErrorView(
            title: "Subs List couldn't load your Subscriptions.",
            onRetry: () => retrySubscriptionData(ref),
          ),
        ),
        data: (subscriptions) {
          if (subscriptions.isEmpty) {
            return _EmptySubscriptions(wide: wide);
          }

          final categoryOptions =
              groupCategoryLabels(subscriptions).entries.toList()..sort(
                (left, right) => left.value.toLowerCase().compareTo(
                  right.value.toLowerCase(),
                ),
              );
          final categoryStillAvailable =
              _categoryFilter != null &&
              categoryOptions.any((entry) => entry.key == _categoryFilter);
          if (_categoryFilter != null && !categoryStillAvailable) {
            final staleFilter = _categoryFilter;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _categoryFilter != staleFilter) return;
              setState(() => _categoryFilter = null);
            });
          }
          final selectedCategory = categoryStillAvailable
              ? _categoryFilter
              : null;

          final filtered =
              subscriptions
                  .where(
                    (subscription) => _matchesFilters(
                      subscription,
                      selectedCategory: selectedCategory,
                    ),
                  )
                  .toList()
                ..sort(_compareSubscriptions);

          int countOf(SubscriptionStatus status) => subscriptions
              .where((subscription) => subscription.status == status)
              .length;
          final summary =
              '${subscriptions.length} tracked · '
              '${countOf(SubscriptionStatus.active)} Active, '
              '${countOf(SubscriptionStatus.paused)} Paused, '
              '${countOf(SubscriptionStatus.canceled)} Canceled';

          return ListView(
            padding: wide
                ? const EdgeInsets.fromLTRB(32, 24, 32, 40)
                : const EdgeInsets.fromLTRB(16, 16, 16, 112),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1024),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (wide) ...[
                        AppPageHeader(
                          title: 'Subscriptions',
                          subtitle: summary,
                          addKey: const Key('subscriptions-add-button'),
                        ),
                        const SizedBox(height: 24),
                      ],
                      _FiltersToolbar(
                        wide: wide,
                        searchController: _searchController,
                        statusFilter: _statusFilter,
                        totalCount: subscriptions.length,
                        statusCounts: {
                          for (final status in SubscriptionStatus.values)
                            status: countOf(status),
                        },
                        categoryFilter: selectedCategory,
                        categoryOptions: categoryOptions,
                        sort: _sort,
                        onSearchChanged: (_) => setState(() {}),
                        onStatusChanged: (value) =>
                            setState(() => _statusFilter = value),
                        onCategoryChanged: (value) =>
                            setState(() => _categoryFilter = value),
                        onSortChanged: (value) {
                          if (value == null) return;
                          setState(() => _sort = value);
                        },
                      ),
                      SizedBox(height: wide ? 24 : 12),
                      if (filtered.isEmpty)
                        _NoResults(onClearFilters: _clearFilters)
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final subscription in filtered)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _SubscriptionRow(
                                  subscription: subscription,
                                  currency: currency,
                                  localeName: localeName,
                                  today: today,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _matchesFilters(
    Subscription subscription, {
    required String? selectedCategory,
  }) {
    if (_statusFilter != null && subscription.status != _statusFilter) {
      return false;
    }
    if (selectedCategory != null &&
        categoryComparisonKey(subscription.category) != selectedCategory) {
      return false;
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return true;

    return subscription.name.toLowerCase().contains(query) ||
        (subscription.category ?? '').toLowerCase().contains(query) ||
        (subscription.notes ?? '').toLowerCase().contains(query);
  }

  int _compareSubscriptions(Subscription left, Subscription right) {
    switch (_sort) {
      case _SubscriptionSort.nextRenewalDate:
        final leftDate = left.nextRenewalDate;
        final rightDate = right.nextRenewalDate;
        if (leftDate == null && rightDate != null) return 1;
        if (leftDate != null && rightDate == null) return -1;
        if (leftDate != null && rightDate != null) {
          final byDate = leftDate.compareTo(rightDate);
          if (byDate != 0) return byDate;
        }
        return _compareNames(left, right);
      case _SubscriptionSort.name:
        return _compareNames(left, right);
      case _SubscriptionSort.monthlyEquivalent:
        final byValue = SubscriptionTotals.monthlyEquivalent(right)
            .compareTo(SubscriptionTotals.monthlyEquivalent(left));
        if (byValue != 0) return byValue;
        return _compareNames(left, right);
    }
  }

  int _compareNames(Subscription left, Subscription right) {
    return left.name.toLowerCase().compareTo(right.name.toLowerCase());
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _statusFilter = null;
      _categoryFilter = null;
    });
  }
}

/// Search, counted status chips, and the Category and Sort selects.
///
/// Mockups: on the phone the search and chips sit straight on the page; on
/// desktop they share a toolbar card with a "Sort: …" select. The mockups
/// have no Category control, so it keeps its place beside Sort.
class _FiltersToolbar extends StatelessWidget {
  const _FiltersToolbar({
    required this.wide,
    required this.searchController,
    required this.statusFilter,
    required this.totalCount,
    required this.statusCounts,
    required this.categoryFilter,
    required this.categoryOptions,
    required this.sort,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onCategoryChanged,
    required this.onSortChanged,
  });

  final bool wide;
  final TextEditingController searchController;
  final SubscriptionStatus? statusFilter;
  final int totalCount;
  final Map<SubscriptionStatus, int> statusCounts;
  final String? categoryFilter;
  final List<MapEntry<String, String>> categoryOptions;
  final _SubscriptionSort sort;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<SubscriptionStatus?> onStatusChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<_SubscriptionSort?> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final searchField = _SearchField(
      controller: searchController,
      onChanged: onSearchChanged,
      inset: wide,
    );
    final categorySelect = _filterSelect<String?>(
      context,
      key: const Key('subscriptions-category-filter'),
      semanticsLabel: 'Category filter',
      value: categoryFilter,
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('All', overflow: TextOverflow.ellipsis),
        ),
        for (final option in categoryOptions)
          DropdownMenuItem<String?>(
            value: option.key,
            child: Text(option.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      selectedItemBuilder: (context) => [
        const Text('Category: All', overflow: TextOverflow.ellipsis),
        for (final option in categoryOptions)
          Text('Category: ${option.value}', overflow: TextOverflow.ellipsis),
      ],
      onChanged: onCategoryChanged,
    );
    final sortSelect = _filterSelect<_SubscriptionSort>(
      context,
      key: const Key('subscriptions-sort'),
      semanticsLabel: 'Sort filter',
      value: sort,
      items: [
        for (final option in _SubscriptionSort.values)
          DropdownMenuItem(
            value: option,
            child: Text(option.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      selectedItemBuilder: (context) => [
        for (final option in _SubscriptionSort.values)
          Text(
            option.selectLabel(hints: wide),
            overflow: TextOverflow.ellipsis,
          ),
      ],
      onChanged: onSortChanged,
    );
    final chips = _StatusChips(
      selected: statusFilter,
      totalCount: totalCount,
      statusCounts: statusCounts,
      wide: wide,
      onChanged: onStatusChanged,
    );
    final stackedSelects = Row(
      children: [
        Expanded(flex: 2, child: categorySelect),
        const SizedBox(width: 8),
        Expanded(flex: 3, child: sortSelect),
      ],
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          searchField,
          const SizedBox(height: 12),
          chips,
          const SizedBox(height: 12),
          stackedSelects,
        ],
      );
    }

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The controls share one row while the search keeps room for its
          // placeholder; a narrower desktop stacks the selects underneath.
          final singleRow = constraints.maxWidth >= 760;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (singleRow)
                Row(
                  children: [
                    Expanded(child: searchField),
                    const SizedBox(width: 12),
                    SizedBox(width: 200, child: categorySelect),
                    const SizedBox(width: 8),
                    SizedBox(width: 264, child: sortSelect),
                  ],
                )
              else ...[
                searchField,
                const SizedBox(height: 12),
                stackedSelects,
              ],
              const SizedBox(height: 12),
              chips,
            ],
          );
        },
      ),
    );
  }
}

/// The mockup's inset `<select>`: label-md text under a 20px caret.
Widget _filterSelect<T>(
  BuildContext context, {
  required Key key,
  required String semanticsLabel,
  required T? value,
  required List<DropdownMenuItem<T>> items,
  required List<Widget> Function(BuildContext) selectedItemBuilder,
  required ValueChanged<T?>? onChanged,
}) {
  final p = context.calm;
  return _FilterSelect(
    semanticsLabel: semanticsLabel,
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        key: key,
        value: value,
        isExpanded: true,
        // Hug the 16px line so the label and caret center together in the
        // 48dp select instead of the caret drifting below the text.
        isDense: true,
        dropdownColor: p.surfaceContainerLowest,
        style: TextStyle(
          fontFamily: 'Instrument Sans',
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: p.onSurface,
        ),
        icon: Icon(AppIcons.expandMore, color: p.onSurfaceVariant, size: 20),
        items: items,
        selectedItemBuilder: selectedItemBuilder,
        onChanged: onChanged,
      ),
    ),
  );
}

class _FilterSelect extends StatelessWidget {
  const _FilterSelect({required this.semanticsLabel, required this.child});

  final String semanticsLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: context.insetFill(light: 0.75, dark: 0.60),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.whiteRim(light: 0.50, dark: 0.10)),
        ),
        child: child,
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.inset,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// An inset inside the desktop toolbar card; on the phone the mockup sets
  /// the search straight on the page with the card fill.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fill = inset
        ? context.insetFill(light: 0.75, dark: 0.60)
        : isDark
        ? p.surfaceContainerLow.withValues(alpha: 0.65)
        : p.surfaceContainerLowest.withValues(alpha: 0.70);
    final rim = BorderSide(
      color: inset
          ? context.whiteRim(light: 0.50, dark: 0.10)
          : context.whiteRim(light: 0.60, dark: 0.15),
    );
    final hintStyle = theme.textTheme.bodyMedium?.copyWith(
      color: p.onSurfaceVariant,
    );

    return TextField(
      key: const Key('subscriptions-search'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: theme.textTheme.bodyMedium?.copyWith(color: p.onSurface),
      decoration: InputDecoration(
        // Mockup: a 20px glyph at `left-3`, text from `pl-10`.
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Icon(AppIcons.search, size: 20, color: p.onSurfaceVariant),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 20,
        ),
        // The mockup's placeholder stays visual; its own semantics label
        // keeps the screen-reader name of the field.
        hint: Text(
          'Search name, category, or notes...',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: hintStyle,
          semanticsLabel: 'Search Subscriptions',
        ),
        filled: true,
        fillColor: fill,
        isDense: true,
        // The mockup's compact field, pinned to a 48dp target even where a
        // smaller text scale shrinks its line.
        constraints: const BoxConstraints(minHeight: 48),
        contentPadding: const EdgeInsets.only(right: 14, top: 14, bottom: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: rim,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: rim,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Status filter as counted chips: "All (8)", "Active (6)", ….
class _StatusChips extends StatelessWidget {
  const _StatusChips({
    required this.selected,
    required this.totalCount,
    required this.statusCounts,
    required this.wide,
    required this.onChanged,
  });

  final SubscriptionStatus? selected;
  final int totalCount;
  final Map<SubscriptionStatus, int> statusCounts;
  final bool wide;
  final ValueChanged<SubscriptionStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Status filter',
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          _StatusChip(
            key: const Key('subscriptions-status-filter-all'),
            label: 'All ($totalCount)',
            selected: selected == null,
            wide: wide,
            onTap: () => onChanged(null),
          ),
          for (final status in SubscriptionStatus.values)
            _StatusChip(
              key: Key('subscriptions-status-filter-${status.name}'),
              label: '${status.label} (${statusCounts[status] ?? 0})',
              selected: selected == status,
              wide: wide,
              onTap: () => onChanged(status),
            ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.wide,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 14 : 12,
                  vertical: wide ? 6 : 4,
                ),
                decoration: BoxDecoration(
                  color: selected
                      // Mockup: `bg-secondary-container/85` when chosen.
                      ? p.secondaryContainer.withValues(alpha: 0.85)
                      : context.insetFill(light: 0.75, dark: 0.60),
                  borderRadius: BorderRadius.circular(999),
                  border: selected
                      ? null
                      : Border.all(
                          color: context.whiteRim(light: 0.50, dark: 0.10),
                        ),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: selected
                        ? p.onSecondaryContainer
                        : p.onSurfaceVariant,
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

class _NoResults extends StatelessWidget {
  const _NoResults({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    return GlassCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        key: const Key('subscriptions-no-results'),
        children: [
          Icon(AppIcons.searchOff, size: 40, color: p.primary),
          const SizedBox(height: 12),
          Text(
            'No Subscriptions match your search or filters.',
            style: theme.textTheme.bodyLarge?.copyWith(color: p.onSurface),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('subscriptions-clear-filters'),
            onPressed: onClearFilters,
            style: TextButton.styleFrom(
              foregroundColor: p.primary,
              minimumSize: const Size(48, 48),
            ),
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }
}

class _EmptySubscriptions extends StatelessWidget {
  const _EmptySubscriptions({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);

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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide) ...[
                  AppPageHeader(
                    title: 'Subscriptions',
                    subtitle: 'Tracked renewals and costs',
                    addKey: const Key('subscriptions-add-button'),
                  ),
                  const SizedBox(height: 24),
                ],
                GlassCard(
                  radius: 24,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    key: const Key('subscriptions-empty-state'),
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
                          AppIcons.receiptLong,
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
                        'Add your first Subscription to start tracking '
                        'renewals.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: p.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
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

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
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
    final p = context.calm;
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 768;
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
    final next = subscription.nextRenewalDate;
    final nextRenewal = next == null ? '—' : shortDate(next);
    final dueSoon = RenewalCalculator.isDueSoon(
      subscription: subscription,
      today: today,
    );
    final status = subscription.status;
    final isActive = status == SubscriptionStatus.active;
    final category = subscription.category;
    final priceStyle = theme.textTheme.titleMedium
        ?.copyWith(color: isActive ? p.onSurface : p.onSurfaceVariant)
        .tabular;
    final captionStyle = theme.textTheme.bodySmall?.copyWith(
      color: p.onSurfaceVariant,
    );
    // Mockup: "Dec 27, 2026 · Entertainment" on the phone; "Next Renewal
    // Date: Dec 27, 2026" on desktop, where an inactive row also says why
    // its price stays out of the totals. Without a category the cycle stands
    // in.
    final subtitle = next == null
        ? 'Next Renewal Date: —'
        : !wide
        ? '$nextRenewal · ${category ?? subscription.billingCycle.label}'
        : isActive
        ? 'Next Renewal Date: $nextRenewal'
        : 'Next Renewal Date: $nextRenewal (excluded from totals)';
    // Mockup: the phone shows the status as text; on desktop only an active
    // row carries a Monthly Equivalent, a Canceled row reads "Ended", and a
    // Paused row has no second line.
    final Widget? caption;
    if (!wide) {
      caption = Text(
        status.label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: switch (status) {
            SubscriptionStatus.active => p.primary,
            SubscriptionStatus.paused =>
              theme.brightness == Brightness.dark ? p.tertiary : p.warning,
            SubscriptionStatus.canceled => p.onSurfaceVariant,
          },
        ),
      );
    } else if (isActive) {
      caption = Text(
        '$monthlyEquivalent Monthly Equivalent',
        textAlign: TextAlign.end,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: captionStyle?.tabular,
      );
    } else if (status == SubscriptionStatus.canceled) {
      caption = Text(
        'Ended',
        textAlign: TextAlign.end,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: captionStyle,
      );
    } else {
      caption = null;
    }

    return GlassCard(
      key: Key('subscription-row-${subscription.id}'),
      radius: 16,
      // Mockup: Paused and Canceled rows sit on the dimmer surface.
      style: isActive ? GlassStyle.regular : GlassStyle.dim,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/subscriptions/${subscription.id}'),
          child: Padding(
            padding: EdgeInsets.all(wide ? 16 : 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CalmAvatar(
                      name: subscription.name,
                      category: category,
                      size: wide ? 44 : 40,
                      radius: 12,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Wrap(
                            spacing: wide ? 8 : 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                subscription.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: p.onSurface,
                                ),
                              ),
                              if (wide && category != null)
                                CategoryBadge(category: category),
                              if (dueSoon)
                                DueSoonBadge(
                                  key: Key(
                                    'subscription-row-due-soon-${subscription.id}',
                                  ),
                                ),
                            ],
                          ),
                          Text(subtitle, style: captionStyle),
                        ],
                      ),
                    ),
                    SizedBox(width: wide ? 12 : 8),
                    // The mockup's `shrink-0` block, capped so a long price
                    // ellipsizes instead of pushing the row past its width.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.45,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            // Mockup: "$14.99 / mo". The phone mockup omits
                            // the cycle, but a real row's price needs it.
                            '$price / ${subscription.billingCycle.shortLabel}',
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: priceStyle,
                          ),
                          ?caption,
                        ],
                      ),
                    ),
                    if (wide) ...[
                      const SizedBox(width: 24),
                      StatusBadge(status: status.label),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
