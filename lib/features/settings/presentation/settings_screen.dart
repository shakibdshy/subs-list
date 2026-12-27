import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/app_info.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/core/notifications/reminder_permission_flow.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/core/notifications/reminder_sync_status.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/core/widgets/loading_view.dart';
import 'package:subs_list/core/widgets/reminder_rationale_dialog.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/reminder_lead_time.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/settings/presentation/currency_picker.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return settingsAsync.when(
      loading: () => const LoadingView(label: 'Loading Settings'),
      error: (error, stackTrace) => Center(
        child: LoadErrorView(
          title: "Subs List couldn't load your settings.",
          onRetry: () => retrySettingsAndDatabase(ref),
        ),
      ),
      data: (settings) => _SettingsView(settings: settings),
    );
  }
}

class _SettingsView extends ConsumerWidget {
  const _SettingsView({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    final currency = CurrencyCatalog.byCode(settings.baseCurrencyCode);
    final syncStatus = ref.watch(reminderSyncStatusProvider);
    final permissionAsync = ref.watch(notificationPermissionStatusProvider);
    final gateway = ref.watch(notificationGatewayProvider);
    final supportsScheduled = gateway.platform.supportsScheduledReminders;
    final permission = permissionAsync.value;
    final subscriptionCount =
        ref.watch(subscriptionsProvider).value?.length ?? 0;

    return ListView(
      key: const Key('settings-screen'),
      padding: wide
          ? const EdgeInsets.fromLTRB(32, 24, 32, 40)
          : const EdgeInsets.fromLTRB(16, 16, 16, 112),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 896),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide) ...[
                  const AppPageHeader(
                    title: 'Settings',
                    subtitle: 'Preferences, Base Currency, and reminders',
                  ),
                  const SizedBox(height: 24),
                ],
                _AppearanceCurrencyCard(
                  settings: settings,
                  currency: currency,
                  wide: wide,
                  onThemeChanged: (preference) => _runUpdate(
                    context,
                    () => ref
                        .read(settingsControllerProvider)
                        .setThemePreference(preference),
                  ),
                  onChangeCurrency: () => _changeBaseCurrency(context, ref),
                ),
                SizedBox(height: wide ? 24 : 16),
                _RemindersCard(
                  settings: settings,
                  wide: wide,
                  supportsScheduled: supportsScheduled,
                  permissionAsync: permissionAsync,
                  permission: permission,
                  syncStatus: syncStatus,
                  onLeadTimeChanged: (days) => _runUpdate(
                    context,
                    () => ref
                        .read(settingsControllerProvider)
                        .setDefaultReminderDays(days),
                  ),
                  onOpenSystemSettings: () => _openSystemSettings(context, ref),
                  onToggleDetails: (value) =>
                      _updateNotificationDetails(context, ref, value),
                  onRetry: () => _manualRetry(context, ref),
                ),
                SizedBox(height: wide ? 24 : 16),
                _PrivacyDataCard(
                  wide: wide,
                  subscriptionCount: subscriptionCount,
                  onOpenPrivacy: () => context.push('/privacy'),
                  onOpenAbout: () => _showPrivacyAboutDialog(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _changeBaseCurrency(BuildContext context, WidgetRef ref) async {
    final selected = await showCurrencyPicker(
      context,
      selectedCode: settings.baseCurrencyCode,
    );

    if (selected == null ||
        selected == settings.baseCurrencyCode ||
        !context.mounted) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Base Currency?'),
        content: Text(
          'Changing Base Currency to $selected keeps existing numeric amounts '
          'unchanged; they are re-labeled as $selected. No conversion is '
          'performed.',
        ),
        actions: [
          TextButton(
            key: const Key('base-currency-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('base-currency-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Change'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await _runUpdate(context, () async {
      await ref.read(settingsControllerProvider).setBaseCurrency(selected);
      await ref.read(reminderSyncControllerProvider).sync();
    });
  }

  Future<void> _updateNotificationDetails(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) {
    return _runUpdate(context, () async {
      await ref
          .read(settingsControllerProvider)
          .setShowNotificationDetails(value);
      await ref.read(reminderSyncControllerProvider).sync();
    });
  }

  Future<void> _manualRetry(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(reminderSyncControllerProvider)
        .manualRetry(showRationale: () => showReminderRationaleDialog(context));
    if (!context.mounted) return;
    if (result == ReminderPermissionResult.denied ||
        result == ReminderPermissionResult.alreadyDenied) {
      showReminderDeniedNotice(context);
    } else if (result == ReminderPermissionResult.failed) {
      showReminderPermissionFailedNotice(context);
    }
  }

  Future<void> _openSystemSettings(BuildContext context, WidgetRef ref) async {
    final opened = await ref
        .read(notificationGatewayProvider)
        .openSystemSettings();
    if (!context.mounted) return;
    ref.invalidate(notificationPermissionStatusProvider);
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open system notification settings.'),
        ),
      );
    }
  }

  void _showPrivacyAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Privacy & about'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AboutSection(
                title: 'Local-only storage',
                body:
                    'Your Subscription data is stored only on this device and '
                    'is not backed up. Milestone 1 has no backup or export; '
                    'uninstalling the app or clearing browser storage deletes '
                    'it.',
              ),
              SizedBox(height: 16),
              _AboutSection(
                title: 'Data protection',
                body:
                    'On Android, iOS, and macOS, data is protected by the OS '
                    'app sandbox and device encryption where available. On '
                    'Windows and Linux it is protected by your OS account and '
                    'any disk encryption you enable. On the web it is stored '
                    'in browser origin storage protected by your browser and '
                    'device security. Subs List has no app-level encryption or '
                    'a biometric/PIN app lock in Milestone 1.',
              ),
              SizedBox(height: 16),
              _AboutSection(
                title: 'Privacy',
                body:
                    'No accounts, analytics, tracking, advertising SDKs, or '
                    'network calls are used in Milestone 1.',
              ),
              SizedBox(height: 16),
              _AboutSection(
                title: 'Reminders',
                body:
                    'Scheduled renewal reminders are available on Android, iOS, '
                    'and macOS. On Windows, Linux, and web, reminders appear '
                    'in-app while the app is open.',
              ),
              SizedBox(height: 16),
              _AboutSection(
                title: 'App version',
                body: '${AppInfo.name} ${AppInfo.versionLabel}',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCurrencyCard extends StatelessWidget {
  const _AppearanceCurrencyCard({
    required this.settings,
    required this.currency,
    required this.wide,
    required this.onThemeChanged,
    required this.onChangeCurrency,
  });

  final AppSettings settings;
  final Currency currency;
  final bool wide;
  final ValueChanged<ThemePreference> onThemeChanged;
  final VoidCallback onChangeCurrency;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.titleMedium?.copyWith(
      color: p.onSurface,
    );

    return _SettingsCard(
      wide: wide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SettingsCardHeading(title: 'Appearance & Currency'),
          SizedBox(height: wide ? 16 : 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              if (wide)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Theme', style: labelStyle),
                    const SizedBox(height: 2),
                    Text(
                      'Switch between Liquid Glass Light and Dark surfaces.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                )
              else
                Text(
                  'Theme',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.onSurface,
                  ),
                ),
              SegmentedToggle<ThemePreference>(
                key: const Key('settings-theme-selector'),
                compact: !wide,
                selected: settings.themePreference,
                onChanged: onThemeChanged,
                options: [
                  for (final preference in ThemePreference.values)
                    SegmentOption<ThemePreference>(
                      value: preference,
                      label: _themeLabel(preference),
                      key: Key('settings-theme-${preference.name}'),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SettingsDivider(color: p.outlineVariant),
          const SizedBox(height: 4),
          ListTile(
            key: const Key('settings-base-currency'),
            contentPadding: EdgeInsets.zero,
            minTileHeight: 56,
            title: Text('Base Currency', style: labelStyle),
            subtitle: Text(
              currency.displayLabel,
              style: theme.textTheme.bodySmall,
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: p.glassLowFill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                '${currency.code} (${currency.symbol})',
                style: CalmText.mono(context, color: p.onSurface, fontSize: 12),
              ),
            ),
            onTap: onChangeCurrency,
          ),
        ],
      ),
    );
  }
}

class _RemindersCard extends StatelessWidget {
  const _RemindersCard({
    required this.settings,
    required this.wide,
    required this.supportsScheduled,
    required this.permissionAsync,
    required this.permission,
    required this.syncStatus,
    required this.onLeadTimeChanged,
    required this.onOpenSystemSettings,
    required this.onToggleDetails,
    required this.onRetry,
  });

  final AppSettings settings;
  final bool wide;
  final bool supportsScheduled;
  final AsyncValue<NotificationPermissionStatus> permissionAsync;
  final NotificationPermissionStatus? permission;
  final ReminderSyncStatus syncStatus;
  final ValueChanged<int> onLeadTimeChanged;
  final VoidCallback onOpenSystemSettings;
  final ValueChanged<bool> onToggleDetails;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      color: p.onSurface,
    );
    final subtitleStyle = theme.textTheme.bodySmall;
    final permissionLabel = permissionAsync.when(
      loading: () => 'Checking…',
      error: (error, stackTrace) => 'Unavailable',
      data: (status) => _permissionStatusLabel(status),
    );

    return _SettingsCard(
      wide: wide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SettingsCardHeading(
            title: wide ? 'Reminders & Notifications' : 'Reminders',
          ),
          SizedBox(height: wide ? 16 : 12),
          Wrap(
            key: const Key('settings-reminder-lead-time'),
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Default reminder lead time', style: titleStyle),
                  const SizedBox(height: 2),
                  Text(
                    reminderLeadTimeLabel(settings.defaultReminderDays),
                    style: subtitleStyle,
                  ),
                ],
              ),
              _LeadTimeDropdown(
                value: settings.defaultReminderDays,
                onChanged: onLeadTimeChanged,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SettingsDivider(color: p.outlineVariant),
          if (supportsScheduled)
            ListTile(
              key: const Key('settings-notification-permission'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: Icon(AppIcons.notifications, color: p.primary),
              title: Text('Reminder permission', style: titleStyle),
              subtitle: Text(permissionLabel, style: subtitleStyle),
              trailing: permission == NotificationPermissionStatus.denied
                  ? TextButton(
                      key: const Key('settings-open-system-settings'),
                      onPressed: onOpenSystemSettings,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Open settings'),
                    )
                  : null,
            )
          else
            ListTile(
              key: const Key('settings-reminders-platform-note'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: Icon(AppIcons.info, color: p.primary),
              title: Text('In-app reminders', style: titleStyle),
              subtitle: Text(
                'Reminders appear in-app while the app is open.',
                style: subtitleStyle,
              ),
            ),
          _SettingsDivider(color: p.outlineVariant),
          SwitchListTile(
            key: const Key('settings-show-notification-details'),
            contentPadding: EdgeInsets.zero,
            title: Text('Show details in notifications', style: titleStyle),
            subtitle: Text(
              settings.showNotificationDetails
                  ? 'Includes Subscription name, price, and renewal date.'
                  : 'Uses generic text with no Subscription details.',
              style: subtitleStyle,
            ),
            value: settings.showNotificationDetails,
            onChanged: onToggleDetails,
          ),
          if (supportsScheduled) ...[
            _SettingsDivider(color: p.outlineVariant),
            ListTile(
              key: const Key('settings-retry-reminders'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: Icon(AppIcons.refresh, color: p.primary),
              title: Text('Retry reminders', style: titleStyle),
              subtitle: Text(
                'Resynchronize scheduled renewal reminders',
                style: subtitleStyle,
              ),
              onTap: onRetry,
            ),
          ],
          if (syncStatus.hasError) ...[
            _SettingsDivider(color: p.outlineVariant),
            ListTile(
              key: const Key('settings-reminder-sync-error'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: Icon(AppIcons.errorOutline, color: p.error),
              title: Text(
                syncStatus.message ?? 'Reminder could not be scheduled.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: p.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: TextButton(
                key: const Key('settings-reminder-sync-retry'),
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: const Text('Retry'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LeadTimeDropdown extends StatelessWidget {
  const _LeadTimeDropdown({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: p.glassLowFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
      ),
      // alignedDropdown removes the menu's default side margins so the open
      // list lines up with the field's full width.
      child: ButtonTheme(
        alignedDropdown: true,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            key: const Key('settings-reminder-lead-time-dropdown'),
            value: value,
            isExpanded: true,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            icon: Icon(
              AppIcons.expandMore,
              size: 18,
              color: p.onSurfaceVariant,
            ),
            style: TextStyle(
              fontFamily: 'Instrument Sans',
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w600,
              color: p.onSurface,
            ),
            dropdownColor: p.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            selectedItemBuilder: (context) => [
              for (
                var days = SettingsDefaults.minReminderDays;
                days <= SettingsDefaults.maxReminderDays;
                days++
              )
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(days == 1 ? '1 day' : '$days days'),
                ),
            ],
            items: [
              for (
                var days = SettingsDefaults.minReminderDays;
                days <= SettingsDefaults.maxReminderDays;
                days++
              )
                DropdownMenuItem<int>(
                  key: Key('reminder-days-$days'),
                  value: days,
                  child: Text('$days'),
                ),
            ],
            onChanged: (days) {
              if (days == null) return;
              onChanged(days);
            },
          ),
        ),
      ),
    );
  }
}

class _PrivacyDataCard extends StatelessWidget {
  const _PrivacyDataCard({
    required this.wide,
    required this.subscriptionCount,
    required this.onOpenPrivacy,
    required this.onOpenAbout,
  });

  final bool wide;
  final int subscriptionCount;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenAbout;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      color: p.onSurface,
    );
    final subtitleStyle = theme.textTheme.bodySmall;

    return _SettingsCard(
      wide: wide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(AppIcons.verifiedUser, size: 20, color: p.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'On-device only',
                      style: titleStyle?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$subscriptionCount '
                      '${subscriptionCount == 1 ? 'subscription' : 'subscriptions'} '
                      'stored locally',
                      style: subtitleStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SettingsDivider(color: p.outlineVariant),
          ListTile(
            key: const Key('settings-privacy-policy'),
            contentPadding: EdgeInsets.zero,
            minTileHeight: 56,
            leading: Icon(AppIcons.policy, color: p.primary),
            title: Text('Privacy policy', style: titleStyle),
            subtitle: Text(
              'How Subs List handles your data',
              style: subtitleStyle,
            ),
            trailing: Icon(AppIcons.chevronRight, color: p.onSurfaceVariant),
            onTap: onOpenPrivacy,
          ),
          _SettingsDivider(color: p.outlineVariant),
          ListTile(
            key: const Key('settings-privacy-about'),
            contentPadding: EdgeInsets.zero,
            minTileHeight: 56,
            leading: Icon(AppIcons.privacyTip, color: p.primary),
            title: Text('Privacy & about', style: titleStyle),
            subtitle: Text(
              'Local-only storage, data protection, and platform reminders',
              style: subtitleStyle,
            ),
            trailing: Icon(AppIcons.chevronRight, color: p.onSurfaceVariant),
            onTap: onOpenAbout,
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.wide, required this.child});

  final bool wide;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 16,
      padding: EdgeInsets.all(wide ? 24 : 16),
      child: child,
    );
  }
}

class _SettingsCardHeading extends StatelessWidget {
  const _SettingsCardHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: p.onSurface,
        fontWeight: FontWeight.w600,
        fontSize: 18,
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: color.withValues(alpha: 0.4),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(body, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

String _permissionStatusLabel(NotificationPermissionStatus status) {
  return switch (status) {
    NotificationPermissionStatus.granted => 'Allowed',
    NotificationPermissionStatus.denied =>
      'Denied — in-app upcoming renewals remain available.',
    NotificationPermissionStatus.undetermined => 'Not requested yet',
  };
}

String _themeLabel(ThemePreference preference) {
  return switch (preference) {
    ThemePreference.system => 'System',
    ThemePreference.light => 'Light',
    ThemePreference.dark => 'Dark',
  };
}

Future<void> _runUpdate(
  BuildContext context,
  Future<void> Function() update,
) async {
  try {
    await update();
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not save settings. Please try again.'),
      ),
    );
  }
}
