import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/app_info.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/core/notifications/reminder_permission_flow.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';
import 'package:subs_list/core/widgets/loading_view.dart';
import 'package:subs_list/core/widgets/reminder_rationale_dialog.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/reminder_lead_time.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/settings/presentation/currency_picker.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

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
    final theme = Theme.of(context);
    final currency = CurrencyCatalog.byCode(settings.baseCurrencyCode);
    final syncStatus = ref.watch(reminderSyncStatusProvider);
    final permissionAsync = ref.watch(notificationPermissionStatusProvider);
    final gateway = ref.watch(notificationGatewayProvider);
    final supportsScheduled = gateway.platform.supportsScheduledReminders;
    final permission = permissionAsync.value;

    return ListView(
      key: const Key('settings-screen'),
      padding: const EdgeInsets.all(24),
      children: [
        Text('Settings', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 24),
        Text('Appearance', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  key: const Key('settings-theme-selector'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preference in ThemePreference.values)
                      ChoiceChip(
                        key: Key('settings-theme-${preference.name}'),
                        label: Text(_themeLabel(preference)),
                        selected: settings.themePreference == preference,
                        onSelected: (_) => _runUpdate(
                          context,
                          () => ref
                              .read(settingsControllerProvider)
                              .setThemePreference(preference),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Preferences', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const Key('settings-base-currency'),
                title: const Text('Base Currency'),
                subtitle: Text(currency.displayLabel),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _changeBaseCurrency(context, ref),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('settings-reminder-lead-time'),
                title: const Text('Default reminder lead time'),
                subtitle: Text(
                  reminderLeadTimeLabel(settings.defaultReminderDays),
                ),
                trailing: DropdownButton<int>(
                  key: const Key('settings-reminder-lead-time-dropdown'),
                  value: settings.defaultReminderDays,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (
                      var days = SettingsDefaults.minReminderDays;
                      days <= SettingsDefaults.maxReminderDays;
                      days++
                    )
                      DropdownMenuItem(
                        key: Key('reminder-days-$days'),
                        value: days,
                        child: Text('$days'),
                      ),
                  ],
                  onChanged: (days) {
                    if (days == null) return;
                    _runUpdate(
                      context,
                      () => ref
                          .read(settingsControllerProvider)
                          .setDefaultReminderDays(days),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Notifications', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              if (supportsScheduled)
                ListTile(
                  key: const Key('settings-notification-permission'),
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Reminder permission'),
                  subtitle: Text(
                    permissionAsync.when(
                      loading: () => 'Checking…',
                      error: (error, stackTrace) => 'Unavailable',
                      data: (status) => _permissionStatusLabel(status),
                    ),
                  ),
                  trailing: permission == NotificationPermissionStatus.denied
                      ? TextButton(
                          key: const Key('settings-open-system-settings'),
                          onPressed: () => _openSystemSettings(context, ref),
                          child: const Text('Open settings'),
                        )
                      : null,
                )
              else
                const ListTile(
                  key: Key('settings-reminders-platform-note'),
                  leading: Icon(Icons.info_outline),
                  title: Text('In-app reminders'),
                  subtitle: Text(
                    'Reminders appear in-app while the app is open.',
                  ),
                ),
              const Divider(height: 1),
              SwitchListTile(
                key: const Key('settings-show-notification-details'),
                title: const Text('Show details in notifications'),
                subtitle: Text(
                  settings.showNotificationDetails
                      ? 'Includes Subscription name, price, and renewal date.'
                      : 'Uses generic text with no Subscription details.',
                ),
                value: settings.showNotificationDetails,
                onChanged: (value) =>
                    _updateNotificationDetails(context, ref, value),
              ),
              if (supportsScheduled) ...[
                const Divider(height: 1),
                ListTile(
                  key: const Key('settings-retry-reminders'),
                  leading: const Icon(Icons.refresh),
                  title: const Text('Retry reminders'),
                  subtitle: const Text(
                    'Resynchronize scheduled renewal reminders',
                  ),
                  onTap: () => _manualRetry(context, ref),
                ),
              ],
              if (syncStatus.hasError) ...[
                const Divider(height: 1),
                ListTile(
                  key: const Key('settings-reminder-sync-error'),
                  leading: Icon(
                    Icons.error_outline,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    syncStatus.message ?? 'Reminder could not be scheduled.',
                  ),
                  trailing: TextButton(
                    key: const Key('settings-reminder-sync-retry'),
                    onPressed: () => _manualRetry(context, ref),
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Privacy', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const Key('settings-privacy-policy'),
                leading: const Icon(Icons.policy_outlined),
                title: const Text('Privacy policy'),
                subtitle: const Text('How Subs List handles your data'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/privacy'),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('settings-privacy-about'),
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy & about'),
                subtitle: const Text(
                  'Local-only storage, data protection, and platform reminders',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPrivacyAboutDialog(context),
              ),
            ],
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
