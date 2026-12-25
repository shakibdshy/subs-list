import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_validation.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

enum _CyclePreset {
  weekly,
  monthly,
  quarterly,
  everySixMonths,
  yearly,
  custom;

  String get label => switch (this) {
    _CyclePreset.weekly => 'Weekly',
    _CyclePreset.monthly => 'Monthly',
    _CyclePreset.quarterly => 'Quarterly',
    _CyclePreset.everySixMonths => 'Every 6 months',
    _CyclePreset.yearly => 'Yearly',
    _CyclePreset.custom => 'Custom',
  };
}

const _categorySuggestions = [
  'Entertainment',
  'Productivity',
  'Utilities',
  'Health',
  'Other',
];

class AddSubscriptionScreen extends ConsumerStatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  ConsumerState<AddSubscriptionScreen> createState() =>
      _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends ConsumerState<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _customCountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();

  _CyclePreset _cyclePreset = _CyclePreset.monthly;
  BillingCycleUnit _customUnit = BillingCycleUnit.month;
  DateTime? _nextRenewalDate;
  String? _dateError;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _customCountController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Currency get _currency {
    final settings = ref.read(appSettingsProvider).value;
    return CurrencyCatalog.byCode(
      settings?.baseCurrencyCode ?? CurrencyCatalog.fallbackCode,
    );
  }

  String get _localeName => ref.read(deviceLocaleNameProvider);

  BillingCycle get _selectedCycle {
    return switch (_cyclePreset) {
      _CyclePreset.weekly => BillingCycle.weekly,
      _CyclePreset.monthly => BillingCycle.monthly,
      _CyclePreset.quarterly => BillingCycle.quarterly,
      _CyclePreset.everySixMonths => BillingCycle.everySixMonths,
      _CyclePreset.yearly => BillingCycle.yearly,
      _CyclePreset.custom => BillingCycle(
        count: int.tryParse(_customCountController.text.trim()) ?? 0,
        unit: _customUnit,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = _currency;

    return Scaffold(
      key: const Key('add-subscription-screen'),
      appBar: AppBar(
        title: const Text('Add Subscription'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              key: const Key('add-subscription-save'),
              onPressed: _isSaving ? null : _submit,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: SafeArea(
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
              DropdownButtonFormField<_CyclePreset>(
                key: const Key('add-subscription-cycle'),
                initialValue: _cyclePreset,
                decoration: const InputDecoration(
                  labelText: 'Billing Cycle',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final preset in _CyclePreset.values)
                    DropdownMenuItem(value: preset, child: Text(preset.label)),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _cyclePreset = value);
                },
              ),
              if (_cyclePreset == _CyclePreset.custom) ...[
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
                        initialValue: _customUnit,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: BillingCycleUnit.day,
                            child: Text('Days'),
                          ),
                          DropdownMenuItem(
                            value: BillingCycleUnit.week,
                            child: Text('Weeks'),
                          ),
                          DropdownMenuItem(
                            value: BillingCycleUnit.month,
                            child: Text('Months'),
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
              const SizedBox(height: 16),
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
                            : MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(_nextRenewalDate!),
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
                  for (final suggestion in _categorySuggestions)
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
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickNextRenewalDate() async {
    final today = ref.read(todayProvider);
    final selected = await showDatePicker(
      context: context,
      initialDate: _nextRenewalDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 100, 12, 31),
    );

    if (selected == null || !mounted) return;
    setState(() {
      _nextRenewalDate = selected;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final dateError = validateNextRenewalDate(
      date: _nextRenewalDate,
      today: ref.read(todayProvider),
    );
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

    final settings = ref.read(appSettingsProvider).value;
    final draft = SubscriptionDraft(
      name: normalizeName(_nameController.text),
      priceMinor: priceResult.minorUnits!,
      billingCycle: _selectedCycle,
      nextRenewalDate: _nextRenewalDate!,
      category: normalizeCategory(_categoryController.text),
      reminderEnabled: true,
      reminderDaysBefore:
          settings?.defaultReminderDays ?? SettingsDefaults.defaultReminderDays,
      notes: normalizeNotes(_notesController.text),
    );

    setState(() => _isSaving = true);

    try {
      await ref.read(subscriptionControllerProvider).create(draft);
      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      context.go('/subscriptions');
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
