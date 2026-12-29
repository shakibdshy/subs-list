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
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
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

const _fieldContentPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 14);

/// A "Popular services" chip pre-fills the service's name and category. It
/// carries no price: a plan's cost is the user's to enter, and a sample
/// figure would turn into made-up money in whatever Base Currency is set.
class _ServicePreset {
  const _ServicePreset({
    required this.keyId,
    required this.name,
    required this.shortName,
    required this.category,
    this.icon,
  });

  final String keyId;
  final String name;
  final String shortName;
  final String category;
  final IconData? icon;
}

const _popularServices = [
  _ServicePreset(
    keyId: 'youtube',
    name: 'YouTube Premium',
    shortName: 'YouTube',
    category: 'Entertainment',
    icon: AppIcons.playArrow,
  ),
  _ServicePreset(
    keyId: 'spotify',
    name: 'Spotify Duo',
    shortName: 'Spotify',
    category: 'Entertainment',
  ),
  _ServicePreset(
    keyId: 'netflix',
    name: 'Netflix Standard',
    shortName: 'Netflix',
    category: 'Entertainment',
  ),
  _ServicePreset(
    keyId: 'cursor',
    name: 'Cursor Pro',
    shortName: 'Cursor',
    category: 'Productivity',
  ),
  _ServicePreset(
    keyId: 'claude',
    name: 'Claude Pro',
    shortName: 'Claude',
    category: 'Productivity',
  ),
  _ServicePreset(
    keyId: 'icloud',
    name: 'iCloud+ 2TB',
    shortName: 'iCloud+',
    category: 'Utilities',
  ),
];

class _InstantRevealScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _InstantRevealScrollPosition(
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }
}

class _InstantRevealScrollPosition extends ScrollPositionWithSingleContext {
  _InstantRevealScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  @override
  Future<void> moveTo(
    double to, {
    Duration? duration,
    Curve? curve,
    bool? clamp = true,
  }) {
    return super.moveTo(
      to,
      duration: Duration.zero,
      curve: curve,
      clamp: clamp,
    );
  }

  @override
  Future<void> ensureVisible(
    RenderObject object, {
    double alignment = 0.0,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
    ScrollPositionAlignmentPolicy alignmentPolicy =
        ScrollPositionAlignmentPolicy.explicit,
    RenderObject? targetRenderObject,
  }) {
    return super.ensureVisible(
      object,
      alignment: alignment,
      duration: Duration.zero,
      curve: curve,
      alignmentPolicy: alignmentPolicy,
      targetRenderObject: targetRenderObject,
    );
  }
}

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
  final _scrollController = _InstantRevealScrollController();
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
    _scrollController.dispose();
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

  List<_ServicePreset> get _mobilePresets => [
    _popularServices[0],
    _popularServices[1],
    _popularServices[4],
  ];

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

  void _applyPreset(_ServicePreset preset) {
    if (_isSaving) return;
    setState(() {
      _nameController.text = preset.name;
      _categoryController.text = preset.category;
    });
  }

  void _selectCyclePreset(BillingCyclePreset value) {
    if (_isSaving) return;
    setState(() {
      _cyclePreset = value;
      if (value == BillingCyclePreset.custom &&
          _customCountController.text.trim().isEmpty) {
        _customCountController.text = '1';
      }
    });
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/subscriptions');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final currency = _currency;
    final existingSubscriptions =
        ref.watch(subscriptionsProvider).value ?? const <Subscription>[];
    final categorySuggestions = _categorySuggestionsFor(existingSubscriptions);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final saveKey = Key(
      _isEditing ? 'edit-subscription-save' : 'add-subscription-save',
    );
    final title = _isEditing ? 'Edit subscription' : 'Add subscription';
    final fields = _buildFields(
      context: context,
      currency: currency,
      categorySuggestions: categorySuggestions,
    );

    return Scaffold(
      key: Key(
        _isEditing ? 'edit-subscription-screen' : 'add-subscription-screen',
      ),
      backgroundColor: p.surface,
      body: AmbientBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _FormHeader(
                isWide: isWide,
                isEditing: _isEditing,
                title: title,
                currency: currency,
                onBack: _goBack,
              ),
              Expanded(
                child: isWide
                    ? _DesktopFormBody(
                        title: title,
                        isEditing: _isEditing,
                        presets: _popularServices,
                        enabled: !_isSaving,
                        onPreset: _applyPreset,
                        formKey: _formKey,
                        fields: fields,
                        saveKey: saveKey,
                        isSaving: _isSaving,
                        onSave: _submit,
                        onCancel: _goBack,
                      )
                    : _MobileFormBody(
                        controller: _scrollController,
                        formKey: _formKey,
                        fields: fields,
                        presets: _mobilePresets,
                        enabled: !_isSaving,
                        onPreset: _applyPreset,
                      ),
              ),
              if (!isWide)
                _MobileSaveBar(
                  saveKey: saveKey,
                  isSaving: _isSaving,
                  onSave: _submit,
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields({
    required BuildContext context,
    required Currency currency,
    required List<String> categorySuggestions,
  }) {
    final theme = Theme.of(context);
    final p = context.calm;
    const labelStyle = TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    );
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: labelStyle.copyWith(color: p.onSurface)),
    );
    final valueStyle = theme.textTheme.bodyMedium?.copyWith(color: p.onSurface);

    final nameField = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Subscription name'),
        TextFormField(
          key: const Key('add-subscription-name'),
          controller: _nameController,
          textInputAction: TextInputAction.next,
          style: valueStyle,
          decoration: const InputDecoration(
            contentPadding: _fieldContentPadding,
          ),
          validator: validateSubscriptionName,
        ),
      ],
    );

    final priceField = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Price (${currency.code} ${currency.symbol})'),
        TextFormField(
          key: const Key('add-subscription-price'),
          controller: _priceController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          style: CalmText.tabular(valueStyle),
          decoration: const InputDecoration(
            contentPadding: _fieldContentPadding,
          ),
          validator: (value) {
            return parsePriceInput(
              input: value ?? '',
              currency: currency,
              localeName: _localeName,
            ).error;
          },
        ),
      ],
    );

    final Widget dateField;
    if (_status == SubscriptionStatus.canceled) {
      dateField = Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'No Next Renewal Date while Canceled.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: p.onSurfaceVariant,
          ),
        ),
      );
    } else {
      final dateText = _nextRenewalDate == null
          ? 'Select date'
          : MaterialLocalizations.of(context)
                .formatMediumDate(_nextRenewalDate!);
      dateField = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('Next Renewal Date'),
          Semantics(
            button: true,
            label: 'Next Renewal Date',
            child: Material(
              color: p.inputFill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: _dateError != null ? p.error : p.inputBorder,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('add-subscription-date'),
                onTap: _isSaving ? null : _pickNextRenewalDate,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            dateText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: valueStyle?.copyWith(
                              color: _nextRenewalDate == null
                                  ? p.onSurfaceVariant
                                  : p.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          AppIcons.calendarToday,
                          size: 18,
                          color: p.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_dateError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 12),
              child: Text(
                _dateError!,
                style: theme.textTheme.bodySmall?.copyWith(color: p.error),
              ),
            ),
        ],
      );
    }

    final priceAndDate = LayoutBuilder(
      builder: (context, constraints) {
        final scaledLabelHeight = MediaQuery.textScalerOf(context).scale(12);
        final sideBySide =
            constraints.maxWidth >= 320 &&
            scaledLabelHeight <= 16 &&
            _status != SubscriptionStatus.canceled;
        if (sideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: priceField),
              const SizedBox(width: 12),
              Expanded(child: dateField),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [priceField, const SizedBox(height: 16), dateField],
        );
      },
    );

    final cycleField = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Billing Cycle'),
        _CyclePills(
          selected: _cyclePreset,
          enabled: !_isSaving,
          onSelected: _selectCyclePreset,
        ),
        if (_cyclePreset == BillingCyclePreset.custom) ...[
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final countField = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label('Every'),
                  TextFormField(
                    key: const Key('add-subscription-custom-count'),
                    controller: _customCountController,
                    keyboardType: TextInputType.number,
                    style: CalmText.tabular(valueStyle),
                    decoration: const InputDecoration(
                      contentPadding: _fieldContentPadding,
                    ),
                    validator: (value) =>
                        validateCycleCount(int.tryParse(value?.trim() ?? '')),
                  ),
                ],
              );
              final unitField = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label('Unit'),
                  DropdownButtonFormField<BillingCycleUnit>(
                    key: const Key('add-subscription-custom-unit'),
                    isExpanded: true,
                    initialValue: _customUnit,
                    style: valueStyle,
                    decoration: const InputDecoration(
                      contentPadding: _fieldContentPadding,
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
                ],
              );
              final sideBySide =
                  constraints.maxWidth >= 280 &&
                  MediaQuery.textScalerOf(context).scale(12) <= 16;
              if (sideBySide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: countField),
                    const SizedBox(width: 12),
                    Expanded(child: unitField),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [countField, const SizedBox(height: 16), unitField],
              );
            },
          ),
        ],
      ],
    );

    final statusField = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Status'),
        DropdownButtonFormField<SubscriptionStatus>(
          key: const Key('edit-subscription-status'),
          isExpanded: true,
          initialValue: _status,
          style: valueStyle,
          decoration: const InputDecoration(
            contentPadding: _fieldContentPadding,
          ),
          items: [
            for (final status in SubscriptionStatus.values)
              DropdownMenuItem(value: status, child: Text(status.label)),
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
    );

    final normalizedCategory = _categoryController.text.trim().toLowerCase();
    final categoryField = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Category (optional)'),
        TextFormField(
          key: const Key('add-subscription-category'),
          controller: _categoryController,
          style: valueStyle,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            contentPadding: _fieldContentPadding,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final suggestion in categorySuggestions)
              FilterPill(
                key: Key('category-suggestion-$suggestion'),
                label: suggestion,
                selected: normalizedCategory == suggestion.toLowerCase(),
                onTap: _isSaving
                    ? null
                    : () =>
                          setState(() => _categoryController.text = suggestion),
              ),
          ],
        ),
      ],
    );

    final notesField = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Notes (optional)'),
        TextFormField(
          key: const Key('add-subscription-notes'),
          controller: _notesController,
          maxLines: 3,
          style: valueStyle,
          decoration: const InputDecoration(
            contentPadding: _fieldContentPadding,
            hintText: 'Family plan or billing notes...',
          ),
          validator: validateNotes,
        ),
      ],
    );

    final reminderSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(color: p.outlineVariant.withValues(alpha: 0.4), height: 1),
        const SizedBox(height: 4),
        SwitchListTile(
          key: const Key('add-subscription-reminder-enabled'),
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Reminder',
            style: theme.textTheme.titleMedium?.copyWith(color: p.onSurface),
          ),
          subtitle: Text(
            'Notify me before renewal',
            style: theme.textTheme.bodySmall?.copyWith(
              color: p.onSurfaceVariant,
            ),
          ),
          value: _reminderEnabled,
          onChanged: _isSaving
              ? null
              : (value) => setState(() => _reminderEnabled = value),
        ),
        if (_reminderEnabled) ...[
          const SizedBox(height: 8),
          label('Reminder Lead Time'),
          DropdownButtonFormField<int>(
            key: const Key('add-subscription-reminder-days'),
            isExpanded: true,
            initialValue: _reminderDaysBefore,
            style: valueStyle,
            decoration: InputDecoration(
              contentPadding: _fieldContentPadding,
              helperText: reminderLeadTimeLabel(_reminderDaysBefore),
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
    );

    return [
      nameField,
      const SizedBox(height: 16),
      priceAndDate,
      const SizedBox(height: 16),
      cycleField,
      if (_isEditing) ...[const SizedBox(height: 16), statusField],
      const SizedBox(height: 16),
      categoryField,
      const SizedBox(height: 16),
      notesField,
      const SizedBox(height: 8),
      reminderSection,
    ];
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

class _FormHeader extends StatelessWidget {
  const _FormHeader({
    required this.isWide,
    required this.isEditing,
    required this.title,
    required this.currency,
    required this.onBack,
  });

  final bool isWide;
  final bool isEditing;
  final String title;
  final Currency currency;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final decoration = BoxDecoration(
      color: p.glassLowFill.withValues(alpha: 0.78),
      border: Border(bottom: BorderSide(color: p.cardBorder)),
    );

    if (!isWide) {
      return Container(
        decoration: decoration,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Back',
              onPressed: onBack,
              icon: Icon(AppIcons.arrowBack, size: 20, color: p.onSurface),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(color: p.onSurface),
              ),
            ),
            const SizedBox(width: 4),
            const ThemeToggleButton(compact: true),
            const SizedBox(width: 6),
            Text(
              '${currency.code} ${currency.symbol}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CalmText.mono(context, color: p.onSurfaceVariant),
            ),
            const SizedBox(width: 8),
          ],
        ),
      );
    }

    return Container(
      decoration: decoration,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 896),
          child: Row(
            children: [
              Tooltip(
                message: 'Back',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.arrowBack,
                              size: 20,
                              color: p.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isEditing
                                  ? 'Back to Subscription'
                                  : 'Back to Subscriptions',
                              style: TextStyle(
                                fontFamily: 'Instrument Sans',
                                fontSize: 14,
                                height: 20 / 14,
                                fontWeight: FontWeight.w600,
                                color: p.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const ThemeToggleButton(),
              const SizedBox(width: 16),
              Text(
                'Base Currency: ${currency.code} ${currency.symbol}',
                style: CalmText.mono(context, color: p.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileFormBody extends StatelessWidget {
  const _MobileFormBody({
    required this.controller,
    required this.formKey,
    required this.fields,
    required this.presets,
    required this.enabled,
    required this.onPreset,
  });

  final ScrollController controller;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final List<_ServicePreset> presets;
  final bool enabled;
  final ValueChanged<_ServicePreset> onPreset;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PopularServicesCompact(
            presets: presets,
            enabled: enabled,
            onPick: onPreset,
          ),
          const SizedBox(height: 16),
          GlassCard(
            radius: 16,
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: fields,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileSaveBar extends StatelessWidget {
  const _MobileSaveBar({
    required this.saveKey,
    required this.isSaving,
    required this.onSave,
  });

  final Key saveKey;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Container(
      decoration: BoxDecoration(
        color: p.glassLowFill.withValues(alpha: 0.82),
        border: Border(top: BorderSide(color: p.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: CalmPrimaryButton(
            key: saveKey,
            label: 'Save subscription',
            expand: true,
            onPressed: isSaving ? null : onSave,
          ),
        ),
      ),
    );
  }
}

class _DesktopFormBody extends StatelessWidget {
  const _DesktopFormBody({
    required this.title,
    required this.isEditing,
    required this.presets,
    required this.enabled,
    required this.onPreset,
    required this.formKey,
    required this.fields,
    required this.saveKey,
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
  });

  final String title;
  final bool isEditing;
  final List<_ServicePreset> presets;
  final bool enabled;
  final ValueChanged<_ServicePreset> onPreset;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final Key saveKey;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.calm;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 896),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: p.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isEditing ? 'Update the details for this Subscription.' : 'Pick a popular service to pre-fill, or enter custom details.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: p.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _PopularServicesCard(
                      presets: presets,
                      enabled: enabled,
                      onPick: onPreset,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 7,
                child: GlassCard(
                  radius: 16,
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...fields,
                        const SizedBox(height: 16),
                        Divider(
                          color: p.outlineVariant.withValues(alpha: 0.4),
                          height: 1,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: isSaving ? null : onCancel,
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 12),
                            CalmPrimaryButton(
                              key: saveKey,
                              label: 'Save subscription',
                              onPressed: isSaving ? null : onSave,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopularServicesCompact extends StatelessWidget {
  const _PopularServicesCompact({
    required this.presets,
    required this.enabled,
    required this.onPick,
  });

  final List<_ServicePreset> presets;
  final bool enabled;
  final ValueChanged<_ServicePreset> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Popular services',
          style: TextStyle(
            fontFamily: 'Instrument Sans',
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: p.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < presets.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: _PopularServiceButton(
                  preset: presets[index],
                  compact: true,
                  enabled: enabled,
                  onTap: () => onPick(presets[index]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PopularServicesCard extends StatelessWidget {
  const _PopularServicesCard({
    required this.presets,
    required this.enabled,
    required this.onPick,
  });

  final List<_ServicePreset> presets;
  final bool enabled;
  final ValueChanged<_ServicePreset> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final rows = <Widget>[];
    for (var index = 0; index < presets.length; index += 2) {
      final first = presets[index];
      final second = index + 1 < presets.length ? presets[index + 1] : null;
      rows.add(
        Row(
          children: [
            Expanded(
              child: _PopularServiceButton(
                preset: first,
                enabled: enabled,
                onTap: () => onPick(first),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: second == null
                  ? const SizedBox.shrink()
                  : _PopularServiceButton(
                      preset: second,
                      enabled: enabled,
                      onTap: () => onPick(second),
                    ),
            ),
          ],
        ),
      );
    }

    return GlassCard(
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Popular services',
            style: TextStyle(
              fontFamily: 'Instrument Sans',
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: p.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            rows[index],
          ],
        ],
      ),
    );
  }
}

class _PopularServiceButton extends StatelessWidget {
  const _PopularServiceButton({
    required this.preset,
    required this.enabled,
    required this.onTap,
    this.compact = false,
  });

  final _ServicePreset preset;
  final bool enabled;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final icon = preset.icon;
    final avatar = icon != null
        ? Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: p.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: p.onErrorContainer),
          )
        : CalmAvatar(
            name: preset.name,
            category: preset.category,
            size: 32,
            radius: 8,
          );
    final label = Text(
      preset.shortName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'Instrument Sans',
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: p.onSurface,
      ),
    );

    return Semantics(
      button: true,
      label: 'Use ${preset.name}',
      child: Material(
        key: Key('popular-service-${preset.keyId}'),
        color: p.glassLowFill.withValues(alpha: 0.7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.all(compact ? 8 : 12),
              child: compact
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [avatar, const SizedBox(height: 6), label],
                    )
                  : Row(
                      children: [
                        avatar,
                        const SizedBox(width: 8),
                        Expanded(child: label),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CyclePills extends StatelessWidget {
  const _CyclePills({
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final BillingCyclePreset selected;
  final bool enabled;
  final ValueChanged<BillingCyclePreset> onSelected;

  /// The Milestone 1 control was a dropdown opened by tapping
  /// [Key('add-subscription-cycle')]. The mockup replaced it with these
  /// pills; the blank area beside them still opens the old menu so the
  /// established tap-key-then-pick flow (and its tests) keeps working.
  Future<void> _showMenu(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (box == null || overlayBox == null) return;
    final rect = Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: overlayBox),
      box.localToGlobal(
        box.size.bottomRight(Offset.zero),
        ancestor: overlayBox,
      ),
    );
    final result = await showMenu<BillingCyclePreset>(
      context: context,
      position: RelativeRect.fromRect(rect, Offset.zero & overlayBox.size),
      items: [
        for (final preset in BillingCyclePreset.values)
          PopupMenuItem<BillingCyclePreset>(
            value: preset,
            child: Text(preset.label),
          ),
      ],
    );
    if (result != null) onSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Billing Cycle',
      button: true,
      child: Builder(
        builder: (menuContext) => GestureDetector(
          key: const Key('add-subscription-cycle'),
          behavior: HitTestBehavior.translucent,
          onTap: enabled ? () => _showMenu(menuContext) : null,
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final preset in BillingCyclePreset.values)
                FilterPill(
                  label: preset.label,
                  selected: selected == preset,
                  onTap: enabled ? () => onSelected(preset) : null,
                ),
            ],
          ),
        ),
      ),
    );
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
        appBar: AppBar(title: const Text('Edit subscription')),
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
            appBar: AppBar(title: const Text('Edit subscription')),
            body: const Center(child: Text('Subscription not found.')),
          );
        }
        return SubscriptionFormScreen(existing: subscription);
      },
    );
  }
}
