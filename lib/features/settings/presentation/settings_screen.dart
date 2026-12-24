import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/settings/presentation/currency_picker.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return settingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Subs List couldn't load your settings."),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(appSettingsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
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
                SegmentedButton<ThemePreference>(
                  key: const Key('settings-theme-selector'),
                  segments: const [
                    ButtonSegment(
                      value: ThemePreference.system,
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemePreference.light,
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemePreference.dark,
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {settings.themePreference},
                  onSelectionChanged: (selection) {
                    if (selection.isEmpty) return;
                    _runUpdate(
                      context,
                      () => ref
                          .read(settingsControllerProvider)
                          .setThemePreference(selection.first),
                    );
                  },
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
                subtitle: Text('${currency.code} · ${currency.name}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _changeBaseCurrency(context, ref),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('settings-reminder-lead-time'),
                title: const Text('Default reminder lead time'),
                subtitle: Text(_daysLabel(settings.defaultReminderDays)),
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
        Text('Privacy', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            key: const Key('settings-privacy-about'),
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy & about'),
            subtitle: const Text(
              'Local-only storage, data protection, and platform reminders',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showPrivacyAboutDialog(context),
          ),
        ),
      ],
    );
  }

  Future<void> _changeBaseCurrency(
    BuildContext context,
    WidgetRef ref,
  ) async {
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

    await _runUpdate(
      context,
      () => ref.read(settingsControllerProvider).setBaseCurrency(selected),
    );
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
                    'Data is protected by the OS app sandbox and device '
                    'encryption. Subs List has no app-level encryption or a '
                    'biometric/PIN app lock in Milestone 1.',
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

String _daysLabel(int days) {
  return days == 1 ? '1 day before renewal' : '$days days before renewal';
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
