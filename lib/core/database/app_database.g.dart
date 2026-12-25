// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _baseCurrencyCodeMeta = const VerificationMeta(
    'baseCurrencyCode',
  );
  @override
  late final GeneratedColumn<String> baseCurrencyCode = GeneratedColumn<String>(
    'base_currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultReminderDaysMeta =
      const VerificationMeta('defaultReminderDays');
  @override
  late final GeneratedColumn<int> defaultReminderDays = GeneratedColumn<int>(
    'default_reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _onboardingCompleteMeta =
      const VerificationMeta('onboardingComplete');
  @override
  late final GeneratedColumn<bool> onboardingComplete = GeneratedColumn<bool>(
    'onboarding_complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_complete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _showNotificationDetailsMeta =
      const VerificationMeta('showNotificationDetails');
  @override
  late final GeneratedColumn<bool> showNotificationDetails =
      GeneratedColumn<bool>(
        'show_notification_details',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("show_notification_details" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _notificationRationaleShownMeta =
      const VerificationMeta('notificationRationaleShown');
  @override
  late final GeneratedColumn<bool> notificationRationaleShown =
      GeneratedColumn<bool>(
        'notification_rationale_shown',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notification_rationale_shown" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _notificationRequestAttemptedMeta =
      const VerificationMeta('notificationRequestAttempted');
  @override
  late final GeneratedColumn<bool> notificationRequestAttempted =
      GeneratedColumn<bool>(
        'notification_request_attempted',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notification_request_attempted" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    baseCurrencyCode,
    defaultReminderDays,
    themeMode,
    onboardingComplete,
    showNotificationDetails,
    notificationRationaleShown,
    notificationRequestAttempted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('base_currency_code')) {
      context.handle(
        _baseCurrencyCodeMeta,
        baseCurrencyCode.isAcceptableOrUnknown(
          data['base_currency_code']!,
          _baseCurrencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseCurrencyCodeMeta);
    }
    if (data.containsKey('default_reminder_days')) {
      context.handle(
        _defaultReminderDaysMeta,
        defaultReminderDays.isAcceptableOrUnknown(
          data['default_reminder_days']!,
          _defaultReminderDaysMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('onboarding_complete')) {
      context.handle(
        _onboardingCompleteMeta,
        onboardingComplete.isAcceptableOrUnknown(
          data['onboarding_complete']!,
          _onboardingCompleteMeta,
        ),
      );
    }
    if (data.containsKey('show_notification_details')) {
      context.handle(
        _showNotificationDetailsMeta,
        showNotificationDetails.isAcceptableOrUnknown(
          data['show_notification_details']!,
          _showNotificationDetailsMeta,
        ),
      );
    }
    if (data.containsKey('notification_rationale_shown')) {
      context.handle(
        _notificationRationaleShownMeta,
        notificationRationaleShown.isAcceptableOrUnknown(
          data['notification_rationale_shown']!,
          _notificationRationaleShownMeta,
        ),
      );
    }
    if (data.containsKey('notification_request_attempted')) {
      context.handle(
        _notificationRequestAttemptedMeta,
        notificationRequestAttempted.isAcceptableOrUnknown(
          data['notification_request_attempted']!,
          _notificationRequestAttemptedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      baseCurrencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_currency_code'],
      )!,
      defaultReminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_reminder_days'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      onboardingComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_complete'],
      )!,
      showNotificationDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_notification_details'],
      )!,
      notificationRationaleShown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_rationale_shown'],
      )!,
      notificationRequestAttempted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_request_attempted'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final String baseCurrencyCode;
  final int defaultReminderDays;
  final String themeMode;
  final bool onboardingComplete;
  final bool showNotificationDetails;
  final bool notificationRationaleShown;
  final bool notificationRequestAttempted;
  const AppSettingsRow({
    required this.id,
    required this.baseCurrencyCode,
    required this.defaultReminderDays,
    required this.themeMode,
    required this.onboardingComplete,
    required this.showNotificationDetails,
    required this.notificationRationaleShown,
    required this.notificationRequestAttempted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['base_currency_code'] = Variable<String>(baseCurrencyCode);
    map['default_reminder_days'] = Variable<int>(defaultReminderDays);
    map['theme_mode'] = Variable<String>(themeMode);
    map['onboarding_complete'] = Variable<bool>(onboardingComplete);
    map['show_notification_details'] = Variable<bool>(showNotificationDetails);
    map['notification_rationale_shown'] = Variable<bool>(
      notificationRationaleShown,
    );
    map['notification_request_attempted'] = Variable<bool>(
      notificationRequestAttempted,
    );
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      baseCurrencyCode: Value(baseCurrencyCode),
      defaultReminderDays: Value(defaultReminderDays),
      themeMode: Value(themeMode),
      onboardingComplete: Value(onboardingComplete),
      showNotificationDetails: Value(showNotificationDetails),
      notificationRationaleShown: Value(notificationRationaleShown),
      notificationRequestAttempted: Value(notificationRequestAttempted),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      baseCurrencyCode: serializer.fromJson<String>(json['baseCurrencyCode']),
      defaultReminderDays: serializer.fromJson<int>(
        json['defaultReminderDays'],
      ),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      onboardingComplete: serializer.fromJson<bool>(json['onboardingComplete']),
      showNotificationDetails: serializer.fromJson<bool>(
        json['showNotificationDetails'],
      ),
      notificationRationaleShown: serializer.fromJson<bool>(
        json['notificationRationaleShown'],
      ),
      notificationRequestAttempted: serializer.fromJson<bool>(
        json['notificationRequestAttempted'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'baseCurrencyCode': serializer.toJson<String>(baseCurrencyCode),
      'defaultReminderDays': serializer.toJson<int>(defaultReminderDays),
      'themeMode': serializer.toJson<String>(themeMode),
      'onboardingComplete': serializer.toJson<bool>(onboardingComplete),
      'showNotificationDetails': serializer.toJson<bool>(
        showNotificationDetails,
      ),
      'notificationRationaleShown': serializer.toJson<bool>(
        notificationRationaleShown,
      ),
      'notificationRequestAttempted': serializer.toJson<bool>(
        notificationRequestAttempted,
      ),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    String? baseCurrencyCode,
    int? defaultReminderDays,
    String? themeMode,
    bool? onboardingComplete,
    bool? showNotificationDetails,
    bool? notificationRationaleShown,
    bool? notificationRequestAttempted,
  }) => AppSettingsRow(
    id: id ?? this.id,
    baseCurrencyCode: baseCurrencyCode ?? this.baseCurrencyCode,
    defaultReminderDays: defaultReminderDays ?? this.defaultReminderDays,
    themeMode: themeMode ?? this.themeMode,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    showNotificationDetails:
        showNotificationDetails ?? this.showNotificationDetails,
    notificationRationaleShown:
        notificationRationaleShown ?? this.notificationRationaleShown,
    notificationRequestAttempted:
        notificationRequestAttempted ?? this.notificationRequestAttempted,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      baseCurrencyCode: data.baseCurrencyCode.present
          ? data.baseCurrencyCode.value
          : this.baseCurrencyCode,
      defaultReminderDays: data.defaultReminderDays.present
          ? data.defaultReminderDays.value
          : this.defaultReminderDays,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      onboardingComplete: data.onboardingComplete.present
          ? data.onboardingComplete.value
          : this.onboardingComplete,
      showNotificationDetails: data.showNotificationDetails.present
          ? data.showNotificationDetails.value
          : this.showNotificationDetails,
      notificationRationaleShown: data.notificationRationaleShown.present
          ? data.notificationRationaleShown.value
          : this.notificationRationaleShown,
      notificationRequestAttempted: data.notificationRequestAttempted.present
          ? data.notificationRequestAttempted.value
          : this.notificationRequestAttempted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('baseCurrencyCode: $baseCurrencyCode, ')
          ..write('defaultReminderDays: $defaultReminderDays, ')
          ..write('themeMode: $themeMode, ')
          ..write('onboardingComplete: $onboardingComplete, ')
          ..write('showNotificationDetails: $showNotificationDetails, ')
          ..write('notificationRationaleShown: $notificationRationaleShown, ')
          ..write('notificationRequestAttempted: $notificationRequestAttempted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    baseCurrencyCode,
    defaultReminderDays,
    themeMode,
    onboardingComplete,
    showNotificationDetails,
    notificationRationaleShown,
    notificationRequestAttempted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.baseCurrencyCode == this.baseCurrencyCode &&
          other.defaultReminderDays == this.defaultReminderDays &&
          other.themeMode == this.themeMode &&
          other.onboardingComplete == this.onboardingComplete &&
          other.showNotificationDetails == this.showNotificationDetails &&
          other.notificationRationaleShown == this.notificationRationaleShown &&
          other.notificationRequestAttempted ==
              this.notificationRequestAttempted);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> baseCurrencyCode;
  final Value<int> defaultReminderDays;
  final Value<String> themeMode;
  final Value<bool> onboardingComplete;
  final Value<bool> showNotificationDetails;
  final Value<bool> notificationRationaleShown;
  final Value<bool> notificationRequestAttempted;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.baseCurrencyCode = const Value.absent(),
    this.defaultReminderDays = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.onboardingComplete = const Value.absent(),
    this.showNotificationDetails = const Value.absent(),
    this.notificationRationaleShown = const Value.absent(),
    this.notificationRequestAttempted = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    required String baseCurrencyCode,
    this.defaultReminderDays = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.onboardingComplete = const Value.absent(),
    this.showNotificationDetails = const Value.absent(),
    this.notificationRationaleShown = const Value.absent(),
    this.notificationRequestAttempted = const Value.absent(),
  }) : baseCurrencyCode = Value(baseCurrencyCode);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? baseCurrencyCode,
    Expression<int>? defaultReminderDays,
    Expression<String>? themeMode,
    Expression<bool>? onboardingComplete,
    Expression<bool>? showNotificationDetails,
    Expression<bool>? notificationRationaleShown,
    Expression<bool>? notificationRequestAttempted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (baseCurrencyCode != null) 'base_currency_code': baseCurrencyCode,
      if (defaultReminderDays != null)
        'default_reminder_days': defaultReminderDays,
      if (themeMode != null) 'theme_mode': themeMode,
      if (onboardingComplete != null) 'onboarding_complete': onboardingComplete,
      if (showNotificationDetails != null)
        'show_notification_details': showNotificationDetails,
      if (notificationRationaleShown != null)
        'notification_rationale_shown': notificationRationaleShown,
      if (notificationRequestAttempted != null)
        'notification_request_attempted': notificationRequestAttempted,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? baseCurrencyCode,
    Value<int>? defaultReminderDays,
    Value<String>? themeMode,
    Value<bool>? onboardingComplete,
    Value<bool>? showNotificationDetails,
    Value<bool>? notificationRationaleShown,
    Value<bool>? notificationRequestAttempted,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      baseCurrencyCode: baseCurrencyCode ?? this.baseCurrencyCode,
      defaultReminderDays: defaultReminderDays ?? this.defaultReminderDays,
      themeMode: themeMode ?? this.themeMode,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      showNotificationDetails:
          showNotificationDetails ?? this.showNotificationDetails,
      notificationRationaleShown:
          notificationRationaleShown ?? this.notificationRationaleShown,
      notificationRequestAttempted:
          notificationRequestAttempted ?? this.notificationRequestAttempted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (baseCurrencyCode.present) {
      map['base_currency_code'] = Variable<String>(baseCurrencyCode.value);
    }
    if (defaultReminderDays.present) {
      map['default_reminder_days'] = Variable<int>(defaultReminderDays.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (onboardingComplete.present) {
      map['onboarding_complete'] = Variable<bool>(onboardingComplete.value);
    }
    if (showNotificationDetails.present) {
      map['show_notification_details'] = Variable<bool>(
        showNotificationDetails.value,
      );
    }
    if (notificationRationaleShown.present) {
      map['notification_rationale_shown'] = Variable<bool>(
        notificationRationaleShown.value,
      );
    }
    if (notificationRequestAttempted.present) {
      map['notification_request_attempted'] = Variable<bool>(
        notificationRequestAttempted.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('baseCurrencyCode: $baseCurrencyCode, ')
          ..write('defaultReminderDays: $defaultReminderDays, ')
          ..write('themeMode: $themeMode, ')
          ..write('onboardingComplete: $onboardingComplete, ')
          ..write('showNotificationDetails: $showNotificationDetails, ')
          ..write('notificationRationaleShown: $notificationRationaleShown, ')
          ..write('notificationRequestAttempted: $notificationRequestAttempted')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, SubscriptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMinorMeta = const VerificationMeta(
    'priceMinor',
  );
  @override
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleCountMeta = const VerificationMeta(
    'cycleCount',
  );
  @override
  late final GeneratedColumn<int> cycleCount = GeneratedColumn<int>(
    'cycle_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleUnitMeta = const VerificationMeta(
    'cycleUnit',
  );
  @override
  late final GeneratedColumn<String> cycleUnit = GeneratedColumn<String>(
    'cycle_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorDateMeta = const VerificationMeta(
    'anchorDate',
  );
  @override
  late final GeneratedColumn<String> anchorDate = GeneratedColumn<String>(
    'anchor_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextRenewalDateMeta = const VerificationMeta(
    'nextRenewalDate',
  );
  @override
  late final GeneratedColumn<String> nextRenewalDate = GeneratedColumn<String>(
    'next_renewal_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reminderDaysBeforeMeta =
      const VerificationMeta('reminderDaysBefore');
  @override
  late final GeneratedColumn<int> reminderDaysBefore = GeneratedColumn<int>(
    'reminder_days_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    priceMinor,
    cycleCount,
    cycleUnit,
    anchorDate,
    nextRenewalDate,
    category,
    reminderEnabled,
    reminderDaysBefore,
    status,
    notes,
    notificationId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubscriptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('price_minor')) {
      context.handle(
        _priceMinorMeta,
        priceMinor.isAcceptableOrUnknown(data['price_minor']!, _priceMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMinorMeta);
    }
    if (data.containsKey('cycle_count')) {
      context.handle(
        _cycleCountMeta,
        cycleCount.isAcceptableOrUnknown(data['cycle_count']!, _cycleCountMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleCountMeta);
    }
    if (data.containsKey('cycle_unit')) {
      context.handle(
        _cycleUnitMeta,
        cycleUnit.isAcceptableOrUnknown(data['cycle_unit']!, _cycleUnitMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleUnitMeta);
    }
    if (data.containsKey('anchor_date')) {
      context.handle(
        _anchorDateMeta,
        anchorDate.isAcceptableOrUnknown(data['anchor_date']!, _anchorDateMeta),
      );
    } else if (isInserting) {
      context.missing(_anchorDateMeta);
    }
    if (data.containsKey('next_renewal_date')) {
      context.handle(
        _nextRenewalDateMeta,
        nextRenewalDate.isAcceptableOrUnknown(
          data['next_renewal_date']!,
          _nextRenewalDateMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_days_before')) {
      context.handle(
        _reminderDaysBeforeMeta,
        reminderDaysBefore.isAcceptableOrUnknown(
          data['reminder_days_before']!,
          _reminderDaysBeforeMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubscriptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubscriptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      )!,
      cycleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_count'],
      )!,
      cycleUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_unit'],
      )!,
      anchorDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_date'],
      )!,
      nextRenewalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_renewal_date'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderDaysBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_days_before'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }
}

class SubscriptionRow extends DataClass implements Insertable<SubscriptionRow> {
  final String id;
  final String name;
  final int priceMinor;
  final int cycleCount;
  final String cycleUnit;
  final String anchorDate;
  final String? nextRenewalDate;
  final String? category;
  final bool reminderEnabled;
  final int reminderDaysBefore;
  final String status;
  final String? notes;
  final int notificationId;
  final int createdAt;
  final int updatedAt;
  const SubscriptionRow({
    required this.id,
    required this.name,
    required this.priceMinor,
    required this.cycleCount,
    required this.cycleUnit,
    required this.anchorDate,
    this.nextRenewalDate,
    this.category,
    required this.reminderEnabled,
    required this.reminderDaysBefore,
    required this.status,
    this.notes,
    required this.notificationId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['price_minor'] = Variable<int>(priceMinor);
    map['cycle_count'] = Variable<int>(cycleCount);
    map['cycle_unit'] = Variable<String>(cycleUnit);
    map['anchor_date'] = Variable<String>(anchorDate);
    if (!nullToAbsent || nextRenewalDate != null) {
      map['next_renewal_date'] = Variable<String>(nextRenewalDate);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_days_before'] = Variable<int>(reminderDaysBefore);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['notification_id'] = Variable<int>(notificationId);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      name: Value(name),
      priceMinor: Value(priceMinor),
      cycleCount: Value(cycleCount),
      cycleUnit: Value(cycleUnit),
      anchorDate: Value(anchorDate),
      nextRenewalDate: nextRenewalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRenewalDate),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      reminderEnabled: Value(reminderEnabled),
      reminderDaysBefore: Value(reminderDaysBefore),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      notificationId: Value(notificationId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SubscriptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubscriptionRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      priceMinor: serializer.fromJson<int>(json['priceMinor']),
      cycleCount: serializer.fromJson<int>(json['cycleCount']),
      cycleUnit: serializer.fromJson<String>(json['cycleUnit']),
      anchorDate: serializer.fromJson<String>(json['anchorDate']),
      nextRenewalDate: serializer.fromJson<String?>(json['nextRenewalDate']),
      category: serializer.fromJson<String?>(json['category']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderDaysBefore: serializer.fromJson<int>(json['reminderDaysBefore']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      notificationId: serializer.fromJson<int>(json['notificationId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'priceMinor': serializer.toJson<int>(priceMinor),
      'cycleCount': serializer.toJson<int>(cycleCount),
      'cycleUnit': serializer.toJson<String>(cycleUnit),
      'anchorDate': serializer.toJson<String>(anchorDate),
      'nextRenewalDate': serializer.toJson<String?>(nextRenewalDate),
      'category': serializer.toJson<String?>(category),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderDaysBefore': serializer.toJson<int>(reminderDaysBefore),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'notificationId': serializer.toJson<int>(notificationId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SubscriptionRow copyWith({
    String? id,
    String? name,
    int? priceMinor,
    int? cycleCount,
    String? cycleUnit,
    String? anchorDate,
    Value<String?> nextRenewalDate = const Value.absent(),
    Value<String?> category = const Value.absent(),
    bool? reminderEnabled,
    int? reminderDaysBefore,
    String? status,
    Value<String?> notes = const Value.absent(),
    int? notificationId,
    int? createdAt,
    int? updatedAt,
  }) => SubscriptionRow(
    id: id ?? this.id,
    name: name ?? this.name,
    priceMinor: priceMinor ?? this.priceMinor,
    cycleCount: cycleCount ?? this.cycleCount,
    cycleUnit: cycleUnit ?? this.cycleUnit,
    anchorDate: anchorDate ?? this.anchorDate,
    nextRenewalDate: nextRenewalDate.present
        ? nextRenewalDate.value
        : this.nextRenewalDate,
    category: category.present ? category.value : this.category,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    notificationId: notificationId ?? this.notificationId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SubscriptionRow copyWithCompanion(SubscriptionsCompanion data) {
    return SubscriptionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      cycleCount: data.cycleCount.present
          ? data.cycleCount.value
          : this.cycleCount,
      cycleUnit: data.cycleUnit.present ? data.cycleUnit.value : this.cycleUnit,
      anchorDate: data.anchorDate.present
          ? data.anchorDate.value
          : this.anchorDate,
      nextRenewalDate: data.nextRenewalDate.present
          ? data.nextRenewalDate.value
          : this.nextRenewalDate,
      category: data.category.present ? data.category.value : this.category,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderDaysBefore: data.reminderDaysBefore.present
          ? data.reminderDaysBefore.value
          : this.reminderDaysBefore,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('cycleCount: $cycleCount, ')
          ..write('cycleUnit: $cycleUnit, ')
          ..write('anchorDate: $anchorDate, ')
          ..write('nextRenewalDate: $nextRenewalDate, ')
          ..write('category: $category, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDaysBefore: $reminderDaysBefore, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('notificationId: $notificationId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    priceMinor,
    cycleCount,
    cycleUnit,
    anchorDate,
    nextRenewalDate,
    category,
    reminderEnabled,
    reminderDaysBefore,
    status,
    notes,
    notificationId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubscriptionRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.priceMinor == this.priceMinor &&
          other.cycleCount == this.cycleCount &&
          other.cycleUnit == this.cycleUnit &&
          other.anchorDate == this.anchorDate &&
          other.nextRenewalDate == this.nextRenewalDate &&
          other.category == this.category &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderDaysBefore == this.reminderDaysBefore &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.notificationId == this.notificationId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SubscriptionsCompanion extends UpdateCompanion<SubscriptionRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> priceMinor;
  final Value<int> cycleCount;
  final Value<String> cycleUnit;
  final Value<String> anchorDate;
  final Value<String?> nextRenewalDate;
  final Value<String?> category;
  final Value<bool> reminderEnabled;
  final Value<int> reminderDaysBefore;
  final Value<String> status;
  final Value<String?> notes;
  final Value<int> notificationId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.cycleCount = const Value.absent(),
    this.cycleUnit = const Value.absent(),
    this.anchorDate = const Value.absent(),
    this.nextRenewalDate = const Value.absent(),
    this.category = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDaysBefore = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    required String id,
    required String name,
    required int priceMinor,
    required int cycleCount,
    required String cycleUnit,
    required String anchorDate,
    this.nextRenewalDate = const Value.absent(),
    this.category = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDaysBefore = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    required int notificationId,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       priceMinor = Value(priceMinor),
       cycleCount = Value(cycleCount),
       cycleUnit = Value(cycleUnit),
       anchorDate = Value(anchorDate),
       notificationId = Value(notificationId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SubscriptionRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? priceMinor,
    Expression<int>? cycleCount,
    Expression<String>? cycleUnit,
    Expression<String>? anchorDate,
    Expression<String>? nextRenewalDate,
    Expression<String>? category,
    Expression<bool>? reminderEnabled,
    Expression<int>? reminderDaysBefore,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<int>? notificationId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (cycleCount != null) 'cycle_count': cycleCount,
      if (cycleUnit != null) 'cycle_unit': cycleUnit,
      if (anchorDate != null) 'anchor_date': anchorDate,
      if (nextRenewalDate != null) 'next_renewal_date': nextRenewalDate,
      if (category != null) 'category': category,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderDaysBefore != null)
        'reminder_days_before': reminderDaysBefore,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (notificationId != null) 'notification_id': notificationId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? priceMinor,
    Value<int>? cycleCount,
    Value<String>? cycleUnit,
    Value<String>? anchorDate,
    Value<String?>? nextRenewalDate,
    Value<String?>? category,
    Value<bool>? reminderEnabled,
    Value<int>? reminderDaysBefore,
    Value<String>? status,
    Value<String?>? notes,
    Value<int>? notificationId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      priceMinor: priceMinor ?? this.priceMinor,
      cycleCount: cycleCount ?? this.cycleCount,
      cycleUnit: cycleUnit ?? this.cycleUnit,
      anchorDate: anchorDate ?? this.anchorDate,
      nextRenewalDate: nextRenewalDate ?? this.nextRenewalDate,
      category: category ?? this.category,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      notificationId: notificationId ?? this.notificationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (cycleCount.present) {
      map['cycle_count'] = Variable<int>(cycleCount.value);
    }
    if (cycleUnit.present) {
      map['cycle_unit'] = Variable<String>(cycleUnit.value);
    }
    if (anchorDate.present) {
      map['anchor_date'] = Variable<String>(anchorDate.value);
    }
    if (nextRenewalDate.present) {
      map['next_renewal_date'] = Variable<String>(nextRenewalDate.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderDaysBefore.present) {
      map['reminder_days_before'] = Variable<int>(reminderDaysBefore.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('cycleCount: $cycleCount, ')
          ..write('cycleUnit: $cycleUnit, ')
          ..write('anchorDate: $anchorDate, ')
          ..write('nextRenewalDate: $nextRenewalDate, ')
          ..write('category: $category, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDaysBefore: $reminderDaysBefore, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('notificationId: $notificationId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final Index idxSubscriptionsNextRenewalDate = Index(
    'idx_subscriptions_next_renewal_date',
    'CREATE INDEX idx_subscriptions_next_renewal_date ON subscriptions (next_renewal_date)',
  );
  late final Index idxSubscriptionsStatus = Index(
    'idx_subscriptions_status',
    'CREATE INDEX idx_subscriptions_status ON subscriptions (status)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    subscriptions,
    idxSubscriptionsNextRenewalDate,
    idxSubscriptionsStatus,
  ];
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      required String baseCurrencyCode,
      Value<int> defaultReminderDays,
      Value<String> themeMode,
      Value<bool> onboardingComplete,
      Value<bool> showNotificationDetails,
      Value<bool> notificationRationaleShown,
      Value<bool> notificationRequestAttempted,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> baseCurrencyCode,
      Value<int> defaultReminderDays,
      Value<String> themeMode,
      Value<bool> onboardingComplete,
      Value<bool> showNotificationDetails,
      Value<bool> notificationRationaleShown,
      Value<bool> notificationRequestAttempted,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseCurrencyCode => $composableBuilder(
    column: $table.baseCurrencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultReminderDays => $composableBuilder(
    column: $table.defaultReminderDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingComplete => $composableBuilder(
    column: $table.onboardingComplete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showNotificationDetails => $composableBuilder(
    column: $table.showNotificationDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationRationaleShown => $composableBuilder(
    column: $table.notificationRationaleShown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationRequestAttempted => $composableBuilder(
    column: $table.notificationRequestAttempted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseCurrencyCode => $composableBuilder(
    column: $table.baseCurrencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultReminderDays => $composableBuilder(
    column: $table.defaultReminderDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingComplete => $composableBuilder(
    column: $table.onboardingComplete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showNotificationDetails => $composableBuilder(
    column: $table.showNotificationDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationRationaleShown => $composableBuilder(
    column: $table.notificationRationaleShown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationRequestAttempted => $composableBuilder(
    column: $table.notificationRequestAttempted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get baseCurrencyCode => $composableBuilder(
    column: $table.baseCurrencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultReminderDays => $composableBuilder(
    column: $table.defaultReminderDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get onboardingComplete => $composableBuilder(
    column: $table.onboardingComplete,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showNotificationDetails => $composableBuilder(
    column: $table.showNotificationDetails,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationRationaleShown => $composableBuilder(
    column: $table.notificationRationaleShown,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationRequestAttempted => $composableBuilder(
    column: $table.notificationRequestAttempted,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> baseCurrencyCode = const Value.absent(),
                Value<int> defaultReminderDays = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> onboardingComplete = const Value.absent(),
                Value<bool> showNotificationDetails = const Value.absent(),
                Value<bool> notificationRationaleShown = const Value.absent(),
                Value<bool> notificationRequestAttempted = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                baseCurrencyCode: baseCurrencyCode,
                defaultReminderDays: defaultReminderDays,
                themeMode: themeMode,
                onboardingComplete: onboardingComplete,
                showNotificationDetails: showNotificationDetails,
                notificationRationaleShown: notificationRationaleShown,
                notificationRequestAttempted: notificationRequestAttempted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String baseCurrencyCode,
                Value<int> defaultReminderDays = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> onboardingComplete = const Value.absent(),
                Value<bool> showNotificationDetails = const Value.absent(),
                Value<bool> notificationRationaleShown = const Value.absent(),
                Value<bool> notificationRequestAttempted = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                baseCurrencyCode: baseCurrencyCode,
                defaultReminderDays: defaultReminderDays,
                themeMode: themeMode,
                onboardingComplete: onboardingComplete,
                showNotificationDetails: showNotificationDetails,
                notificationRationaleShown: notificationRationaleShown,
                notificationRequestAttempted: notificationRequestAttempted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      required String id,
      required String name,
      required int priceMinor,
      required int cycleCount,
      required String cycleUnit,
      required String anchorDate,
      Value<String?> nextRenewalDate,
      Value<String?> category,
      Value<bool> reminderEnabled,
      Value<int> reminderDaysBefore,
      Value<String> status,
      Value<String?> notes,
      required int notificationId,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> priceMinor,
      Value<int> cycleCount,
      Value<String> cycleUnit,
      Value<String> anchorDate,
      Value<String?> nextRenewalDate,
      Value<String?> category,
      Value<bool> reminderEnabled,
      Value<int> reminderDaysBefore,
      Value<String> status,
      Value<String?> notes,
      Value<int> notificationId,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleCount => $composableBuilder(
    column: $table.cycleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycleUnit => $composableBuilder(
    column: $table.cycleUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorDate => $composableBuilder(
    column: $table.anchorDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextRenewalDate => $composableBuilder(
    column: $table.nextRenewalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderDaysBefore => $composableBuilder(
    column: $table.reminderDaysBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleCount => $composableBuilder(
    column: $table.cycleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycleUnit => $composableBuilder(
    column: $table.cycleUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorDate => $composableBuilder(
    column: $table.anchorDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextRenewalDate => $composableBuilder(
    column: $table.nextRenewalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderDaysBefore => $composableBuilder(
    column: $table.reminderDaysBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cycleCount => $composableBuilder(
    column: $table.cycleCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cycleUnit =>
      $composableBuilder(column: $table.cycleUnit, builder: (column) => column);

  GeneratedColumn<String> get anchorDate => $composableBuilder(
    column: $table.anchorDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextRenewalDate => $composableBuilder(
    column: $table.nextRenewalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderDaysBefore => $composableBuilder(
    column: $table.reminderDaysBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          SubscriptionRow,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (
            SubscriptionRow,
            BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow>,
          ),
          SubscriptionRow,
          PrefetchHooks Function()
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> priceMinor = const Value.absent(),
                Value<int> cycleCount = const Value.absent(),
                Value<String> cycleUnit = const Value.absent(),
                Value<String> anchorDate = const Value.absent(),
                Value<String?> nextRenewalDate = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderDaysBefore = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> notificationId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                name: name,
                priceMinor: priceMinor,
                cycleCount: cycleCount,
                cycleUnit: cycleUnit,
                anchorDate: anchorDate,
                nextRenewalDate: nextRenewalDate,
                category: category,
                reminderEnabled: reminderEnabled,
                reminderDaysBefore: reminderDaysBefore,
                status: status,
                notes: notes,
                notificationId: notificationId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int priceMinor,
                required int cycleCount,
                required String cycleUnit,
                required String anchorDate,
                Value<String?> nextRenewalDate = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderDaysBefore = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required int notificationId,
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                id: id,
                name: name,
                priceMinor: priceMinor,
                cycleCount: cycleCount,
                cycleUnit: cycleUnit,
                anchorDate: anchorDate,
                nextRenewalDate: nextRenewalDate,
                category: category,
                reminderEnabled: reminderEnabled,
                reminderDaysBefore: reminderDaysBefore,
                status: status,
                notes: notes,
                notificationId: notificationId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionsTable, SubscriptionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SubscriptionsTable,
                    SubscriptionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      SubscriptionRow,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (
        SubscriptionRow,
        BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow>,
      ),
      SubscriptionRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
}
