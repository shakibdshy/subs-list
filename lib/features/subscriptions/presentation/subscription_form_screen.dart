import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/core/formatting/money_formatter.dart';
import 'package:subs_list/core/notifications/reminder_permission_flow.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/core/widgets/loading_view.dart';
import 'package:subs_list/core/widgets/reminder_rationale_dialog.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/reminder_lead_time.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_validation.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

const _categorySuggestions = [
  'Entertainment',
  'Productivity',
  'Utilities',
  'Health',
  'Other',
];

class SubscriptionFormScreen extends ConsumerStatefulWidget {
  const SubscriptionFormScreen({this.existing, super.key});

  final Subscription? existing;

  @override
  ConsumerState<SubscriptionFormScreen> createState() =>
      _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState
    extends ConsumerState<SubscriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _customCountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();

  BillingCyclePreset _cyclePreset = BillingCyclePreset.monthly;
  BillingCycleUnit _customUnit = BillingCycleUnit.month;
  SubscriptionStatus _status = SubscriptionStatus.active;
  DateTime? _nextRenewalDate;
  bool _dateWasPicked = false;
  String? _dateError;
  bool _reminderEnabled = true;
  int _reminderDaysBefore = SettingsDefaults.defaultReminderDays;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing == null) {
      _reminderDaysBefore =
          ref.read(appSettingsProvider).value?.defaultReminderDays ??
          SettingsDefaults.defaultReminderDays;
      return;
    }

    _nameController.text = existing.name;
    _priceController.text = _initialPriceText(existing);
    _categoryController.text = existing.category ?? '';
    _notesController.text = existing.notes ?? '';
    _status = existing.status;
    _nextRenewalDate = existing.nextRenewalDate;
    _reminderEnabled = existing.reminderEnabled;
    _reminderDaysBefore = existing.reminderDaysBefore;

    _cyclePreset = _presetFor(existing.billingCycle);
    if (_cyclePreset == BillingCyclePreset.custom) {
      _customCountController.text = existing.billingCycle.count.toString();
      _customUnit = isCustomBillingCycleUnitAllowed(existing.billingCycle.unit)
          ? existing.billingCycle.unit
          : BillingCycleUnit.month;
    }
  }

  @override
  void didUpdateWidget(covariant SubscriptionFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final existing = widget.existing;
    if (existing == null || _dateWasPicked) return;

    final previous = oldWidget.existing;
    if (previous?.nextRenewalDate != existing.nextRenewalDate &&
        _status != SubscriptionStatus.canceled) {
      _nextRenewalDate = existing.nextRenewalDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _customCountController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Currency get _currency => ref.read(baseCurrencyProvider);

  String get _localeName => ref.read(deviceLocaleNameProvider);

  String _initialPriceText(Subscription existing) {
    final raw = formatMinorUnitsForInput(existing.priceMinor, _currency);
    final decimalSeparator = decimalSeparatorForLocale(_localeName);
    return decimalSeparator == '.'
        ? raw
        : raw.replaceAll('.', decimalSeparator);
  }

  BillingCyclePreset _presetFor(BillingCycle cycle) {
    for (final preset in BillingCyclePreset.values) {
      final presetCycle = preset.cycle;
      if (presetCycle != null &&
          presetCycle.count == cycle.count &&
          presetCycle.unit == cycle.unit) {
        return preset;
      }
    }
    return BillingCyclePreset.custom;
  }

  BillingCycle get _selectedCycle {
    if (_cyclePreset != BillingCyclePreset.custom) {
      return _cyclePreset.cycle!;
    }
    return BillingCycle(
      count: int.tryParse(_customCountController.text.trim()) ?? 0,
      unit: _customUnit,
    );
  }

  List<String> _categorySuggestionsFor(Iterable<Subscription> subscriptions) {
    final existing = groupCategoryLabels(subscriptions).values;
    final labels = <String>[];
    final seen = <String>{};

    for (final label in [...existing, ..._categorySuggestions]) {
      if (seen.add(label.toLowerCase())) {
        labels.add(label);
      }
    }
    return labels;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = _currency;
    final existingSubscriptions =
        ref.watch(subscriptionsProvider).value ?? const <Subscription>[];
    final categorySuggestions = _categorySuggestionsFor(existingSubscriptions);

    return Scaffold(
      key: Key(
        _isEditing ? 'edit-subscription-screen' : 'add-subscription-screen',
      ),
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Subscription' : 'Add Subscription',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              key: Key(
                _isEditing ? 'edit-subscription-save' : 'add-subscription-save',
              ),
              onPressed: _isSaving ? null : _submit,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  TextFormField(
                    key: const Key('add-subscription-name'),
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateSubscriptionName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('add-subscription-price'),
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Price',
                      helperText: 'In ${currency.code}',
                      prefixText: '${currency.symbol} ',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      return parsePriceInput(
                        input: value ?? '',
                        currency: currency,
                        localeName: _localeName,
                      ).error;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<BillingCyclePreset>(
                    key: const Key('add-subscription-cycle'),
                    isExpanded: true,
                    initialValue: _cyclePreset,
                    decoration: const InputDecoration(
                      labelText: 'Billing Cycle',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final preset in BillingCyclePreset.values)
                        DropdownMenuItem(
                          value: preset,
                          child: Text(preset.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _cyclePreset = value);
                    },
                  ),
                  if (_cyclePreset == BillingCyclePreset.custom) ...[
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            key: const Key('add-subscription-custom-count'),
                            controller: _customCountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Every',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) => validateCycleCount(
                              int.tryParse(value?.trim() ?? ''),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<BillingCycleUnit>(
                            key: const Key('add-subscription-custom-unit'),
                            isExpanded: true,
                            initialValue: _customUnit,
                            decoration: const InputDecoration(
                              labelText: 'Unit',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              for (final unit in BillingCycleUnit.values.where(
                                isCustomBillingCycleUnitAllowed,
                              ))
                                DropdownMenuItem(
                                  value: unit,
                                  child: Text(unit.pluralLabel),
                                ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _customUnit = value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_isEditing) ...[
                    const SizedBox(height: 16),
                    DropdownButtonFormField<SubscriptionStatus>(
                      key: const Key('edit-subscription-status'),
                      isExpanded: true,
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final status in SubscriptionStatus.values)
                          DropdownMenuItem(
                            value: status,
                            child: Text(status.label),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _status = value;
                          if (_status == SubscriptionStatus.canceled) {
                            _nextRenewalDate = null;
                            _dateError = null;
                          }
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_status == SubscriptionStatus.canceled)
                    Text(
                      'No Next Renewal Date while Canceled.',
                      style: theme.textTheme.bodyMedium,
                    )
                  else ...[
                    OutlinedButton(
                      key: const Key('add-subscription-date'),
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      onPressed: _isSaving ? null : _pickNextRenewalDate,
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _nextRenewalDate == null
                                  ? 'Select Next Renewal Date'
                                  : MaterialLocalizations.of(context)
                                        .formatMediumDate(_nextRenewalDate!),
                            ),
                          ),
                          const Icon(Icons.expand_more),
                        ],
                      ),
                    ),
                    if (_dateError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 12),
                        child: Text(
                          _dateError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('add-subscription-category'),
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      helperText: 'Optional',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final suggestion in categorySuggestions)
                        ActionChip(
                          key: Key('category-suggestion-$suggestion'),
                          label: Text(suggestion),
                          onPressed: _isSaving
                              ? null
                              : () => setState(
                                  () => _categoryController.text = suggestion,
                                ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('add-subscription-notes'),
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      helperText: 'Optional',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateNotes,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    key: const Key('add-subscription-reminder-enabled'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reminder'),
                    subtitle: const Text('Notify me before renewal'),
                    value: _reminderEnabled,
                    onChanged: _isSaving
                        ? null
                        : (value) => setState(() => _reminderEnabled = value),
                  ),
                  if (_reminderEnabled) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      key: const Key('add-subscription-reminder-days'),
                      isExpanded: true,
                      initialValue: _reminderDaysBefore,
                      decoration: InputDecoration(
                        labelText: 'Reminder Lead Time',
                        helperText: reminderLeadTimeLabel(_reminderDaysBefore),
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (
                          var days = SettingsDefaults.minReminderDays;
                          days <= SettingsDefaults.maxReminderDays;
                          days++
                        )
                          DropdownMenuItem(
                            key: Key('subscription-reminder-days-$days'),
                            value: days,
                            child: Text('$days'),
                          ),
                      ],
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() => _reminderDaysBefore = value);
                            },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickNextRenewalDate() async {
    final today = dateOnly(ref.read(nowProvider)());
    final current = _nextRenewalDate;
    final initialDate = current == null || current.isBefore(today)
        ? today
        : current;
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(today.year + 100, 12, 31),
    );

    if (selected == null || !mounted) return;
    setState(() {
      _nextRenewalDate = selected;
      _dateWasPicked = true;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final today = dateOnly(ref.read(nowProvider)());
    final dateError = _status == SubscriptionStatus.canceled
        ? null
        : validateNextRenewalDate(date: _nextRenewalDate, today: today);
    setState(() => _dateError = dateError);

    final formValid = _formKey.currentState?.validate() ?? false;
    if (dateError != null || !formValid) return;

    final currency = _currency;
    final priceResult = parsePriceInput(
      input: _priceController.text,
      currency: currency,
      localeName: _localeName,
    );
    if (!priceResult.isValid || priceResult.minorUnits == null) return;

    final existing = widget.existing;
    final draft = SubscriptionDraft(
      name: normalizeName(_nameController.text),
      priceMinor: priceResult.minorUnits!,
      billingCycle: _selectedCycle,
      nextRenewalDate: _status == SubscriptionStatus.canceled
          ? null
          : _nextRenewalDate!,
      category: normalizeCategory(_categoryController.text),
      reminderEnabled: _reminderEnabled,
      reminderDaysBefore: _reminderDaysBefore,
      notes: normalizeNotes(_notesController.text),
      status: _status,
    );

    final shouldAttemptAutoPrompt =
        draft.reminderEnabled && draft.status == SubscriptionStatus.active;

    setState(() => _isSaving = true);

    try {
      final repository = ref.read(subscriptionRepositoryProvider);
      final saved = existing == null
          ? await repository.create(draft)
          : await repository.update(existing.id, draft);
      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();

      final syncController = ref.read(reminderSyncControllerProvider);
      if (shouldAttemptAutoPrompt) {
        final result = await syncController.handleAutomaticReminderSave(
          showRationale: () => showReminderRationaleDialog(context),
          subscriptionId: saved.id,
        );
        if (!mounted) return;
        if (result == ReminderPermissionResult.denied ||
            result == ReminderPermissionResult.alreadyDenied) {
          showReminderDeniedNotice(context);
        } else if (result == ReminderPermissionResult.failed) {
          showReminderPermissionFailedNotice(context);
        } else if (result == ReminderPermissionResult.notSupported) {
          showInAppRemindersNotice(context);
        }
      } else {
        await syncController.sync(subscriptionId: saved.id);
        if (!mounted) return;
      }

      if (existing == null) {
        context.go('/subscriptions');
      } else {
        context.go('/subscriptions/${existing.id}');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the Subscription. Please try again.'),
        ),
      );
    }
  }
}

class EditSubscriptionScreen extends ConsumerWidget {
  const EditSubscriptionScreen({required this.subscriptionId, super.key});

  final String subscriptionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionAsync = ref.watch(
      subscriptionByIdProvider(subscriptionId),
    );

    return subscriptionAsync.when(
      loading: () =>
          const Scaffold(body: LoadingView(label: 'Loading Subscription')),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: const Text('Edit Subscription')),
        body: Center(
          child: LoadErrorView(
            title: "Subs List couldn't load this Subscription.",
            onRetry: () {
              retrySubscriptionData(ref);
              ref.invalidate(subscriptionByIdProvider(subscriptionId));
            },
          ),
        ),
      ),
      data: (subscription) {
        if (subscription == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit Subscription')),
            body: const Center(child: Text('Subscription not found.')),
          );
        }
        return SubscriptionFormScreen(existing: subscription);
      },
    );
  }
}
