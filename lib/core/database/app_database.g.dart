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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    baseCurrencyCode,
    defaultReminderDays,
    themeMode,
    onboardingComplete,
    showNotificationDetails,
    notificationRationaleShown,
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
  const AppSettingsRow({
    required this.id,
    required this.baseCurrencyCode,
    required this.defaultReminderDays,
    required this.themeMode,
    required this.onboardingComplete,
    required this.showNotificationDetails,
    required this.notificationRationaleShown,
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
          ..write('notificationRationaleShown: $notificationRationaleShown')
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
          other.notificationRationaleShown == this.notificationRationaleShown);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> baseCurrencyCode;
  final Value<int> defaultReminderDays;
  final Value<String> themeMode;
  final Value<bool> onboardingComplete;
  final Value<bool> showNotificationDetails;
  final Value<bool> notificationRationaleShown;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.baseCurrencyCode = const Value.absent(),
    this.defaultReminderDays = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.onboardingComplete = const Value.absent(),
    this.showNotificationDetails = const Value.absent(),
    this.notificationRationaleShown = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    required String baseCurrencyCode,
    this.defaultReminderDays = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.onboardingComplete = const Value.absent(),
    this.showNotificationDetails = const Value.absent(),
    this.notificationRationaleShown = const Value.absent(),
  }) : baseCurrencyCode = Value(baseCurrencyCode);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? baseCurrencyCode,
    Expression<int>? defaultReminderDays,
    Expression<String>? themeMode,
    Expression<bool>? onboardingComplete,
    Expression<bool>? showNotificationDetails,
    Expression<bool>? notificationRationaleShown,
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
          ..write('notificationRationaleShown: $notificationRationaleShown')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [appSettings];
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
              }) => AppSettingsCompanion(
                id: id,
                baseCurrencyCode: baseCurrencyCode,
                defaultReminderDays: defaultReminderDays,
                themeMode: themeMode,
                onboardingComplete: onboardingComplete,
                showNotificationDetails: showNotificationDetails,
                notificationRationaleShown: notificationRationaleShown,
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
              }) => AppSettingsCompanion.insert(
                id: id,
                baseCurrencyCode: baseCurrencyCode,
                defaultReminderDays: defaultReminderDays,
                themeMode: themeMode,
                onboardingComplete: onboardingComplete,
                showNotificationDetails: showNotificationDetails,
                notificationRationaleShown: notificationRationaleShown,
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
