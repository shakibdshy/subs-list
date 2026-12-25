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
import 'package:subs_list/features/subscriptions/domain/subscription_validation.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

enum _SubscriptionSort { nextRenewalDate, name, monthlyEquivalent }

extension on _SubscriptionSort {
  String get label => switch (this) {
    _SubscriptionSort.nextRenewalDate => 'Next Renewal Date',
    _SubscriptionSort.name => 'Name',
    _SubscriptionSort.monthlyEquivalent => 'Monthly Equivalent',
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

    return Scaffold(
      key: const Key('subscriptions-screen'),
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
            return const _EmptySubscriptions();
          }

          final categoryOptions = groupCategoryLabels(subscriptions).entries
              .toList()
            ..sort(
              (left, right) =>
                  left.value.toLowerCase().compareTo(right.value.toLowerCase()),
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

          final filtered = subscriptions
              .where(
                (subscription) => _matchesFilters(
                  subscription,
                  selectedCategory: selectedCategory,
                ),
              )
              .toList()
            ..sort(_compareSubscriptions);

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
            children: [
              Text(
                'Subscriptions',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('subscriptions-search'),
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Search Subscriptions',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Column(
                children: [
                  _FilterBox(
                    label: 'Status',
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<SubscriptionStatus?>(
                        key: const Key('subscriptions-status-filter'),
                        value: _statusFilter,
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem<SubscriptionStatus?>(
                            value: null,
                            child: Text('All'),
                          ),
                          for (final status in SubscriptionStatus.values)
                            DropdownMenuItem<SubscriptionStatus?>(
                              value: status,
                              child: Text(status.label),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _statusFilter = value),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _FilterBox(
                    label: 'Category',
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        key: const Key('subscriptions-category-filter'),
                        value: selectedCategory,
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All'),
                          ),
                          for (final option in categoryOptions)
                            DropdownMenuItem<String?>(
                              value: option.key,
                              child: Text(option.value),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _categoryFilter = value),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _FilterBox(
                    label: 'Sort',
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<_SubscriptionSort>(
                        key: const Key('subscriptions-sort'),
                        value: _sort,
                        isExpanded: true,
                        items: [
                          for (final sort in _SubscriptionSort.values)
                            DropdownMenuItem(
                              value: sort,
                              child: Text(sort.label),
                            ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _sort = value);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                _NoResults(onClearFilters: _clearFilters)
              else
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
        final byValue = SubscriptionTotals.monthlyEquivalent(
          right,
        ).compareTo(SubscriptionTotals.monthlyEquivalent(left));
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

class _FilterBox extends StatelessWidget {
  const _FilterBox({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final labelText = ExcludeSemantics(
      child: Text('$label:', style: theme.textTheme.labelMedium),
    );
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;

    return Semantics(
      label: '$label filter',
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          border: Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: largeText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  labelText,
                  const SizedBox(height: 4),
                  SizedBox(width: double.infinity, child: child),
                ],
              )
            : Row(
                children: [
                  SizedBox(width: 82, child: labelText),
                  const SizedBox(width: 8),
                  Expanded(child: child),
                ],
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
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        key: const Key('subscriptions-no-results'),
        children: [
          Icon(
            Icons.search_off,
            size: 40,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'No Subscriptions match your search or filters.',
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('subscriptions-clear-filters'),
            onPressed: onClearFilters,
            child: const Text('Clear filters'),
          ),
        ],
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
    required this.today,
  });

  final Subscription subscription;
  final Currency currency;
  final String localeName;
  final DateTime today;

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
    final dueSoon = RenewalCalculator.isDueSoon(
      subscription: subscription,
      today: today,
    );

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
            if (dueSoon)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Chip(
                  key: Key('subscription-row-due-soon-${subscription.id}'),
                  label: const Text('Due Soon'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: theme.colorScheme.tertiaryContainer,
                  side: BorderSide.none,
                ),
              ),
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
