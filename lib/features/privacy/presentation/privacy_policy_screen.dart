import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/features/privacy/presentation/support_screen.dart';

const _heroForeground = Color(0xFFFFFFFF);
const _heroMuted = Color(0xFFA3FAEF);

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const effectiveDate = 'December 25, 2026';
  static const supportUrl = AppSupport.publicUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.calm;
    final canGoBack = context.canPop();

    return AmbientBackdrop(
      child: Scaffold(
        key: const Key('privacy-policy-screen'),
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: canGoBack
              ? null
              : IconButton(
                  key: const Key('privacy-open-app-button'),
                  tooltip: 'Open Subs List',
                  icon: const Icon(AppIcons.home),
                  onPressed: () => context.go('/'),
                ),
          title: const Text('Privacy Policy'),
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  GlassCard(
                    style: GlassStyle.hero,
                    radius: 16,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subs List Privacy Policy',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: _heroForeground,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Effective $effectiveDate',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: _heroMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Subs List is a local-first Subscription tracker. '
                          'Your Subscription data stays on your device in '
                          'Milestone 1.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _heroForeground.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _PolicyCard(
                    title: 'Data stored on your device',
                    paragraphs: [
                      'Subs List stores the information you enter about each '
                          'Subscription: its name, price, Billing Cycle, Anchor '
                          'Date, Next Renewal Date, optional Category and notes, '
                          'status, reminder settings, and a local reminder ID.',
                      'Settings you choose are also stored locally, including '
                          'your Base Currency, default Reminder Lead Time, theme, '
                          'notification preferences, and onboarding state.',
                      'On mobile and desktop this data is kept in the app\'s '
                          'local database. On the web it is kept in your '
                          'browser\'s local site storage for the Subs List site.',
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _PolicyCard(
                    title: 'No accounts, analytics, or network calls',
                    paragraphs: [
                      'Milestone 1 has no user accounts and requires no sign-in. '
                          'Subs List includes no analytics, tracking, crash '
                          'reporting, or advertising SDKs, and makes no network '
                          'requests.',
                      'Your Subscription data is never sent to us or to any third '
                          'party. There are no cloud features or household '
                          'sharing in Milestone 1.',
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _PolicyCard(
                    title: 'No backup or export in Milestone 1',
                    paragraphs: [
                      'Milestone 1 has no backup or export feature. Your data is '
                          'not backed up by Subs List.',
                      'Uninstalling the app or clearing browser site storage '
                          'deletes your local data. Keep this in mind before '
                          'removing the app or resetting a device.',
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _PolicyCard(
                    title: 'Local notifications and reminders',
                    paragraphs: [
                      'On Android, iOS, and macOS, Subs List can schedule local '
                          'renewal reminders on your device. Notification '
                          'permission is optional and is requested contextually '
                          'when you save or enable a reminder. Denying permission '
                          'does not stop you from using Subs List; Due Soon and '
                          'upcoming renewals remain visible in the app.',
                      'Detailed notifications include the Subscription name, '
                          'formatted price, renewal date, and timing. If you turn '
                          'off "Show details in notifications" in Settings, '
                          'reminders use generic text with no Subscription name, '
                          'price, or date.',
                      'On Windows, Linux, and web, reminders appear in-app while '
                          'the app is open. Subs List does not operate a remote '
                          'notification server.',
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _PolicyCard(
                    title: 'Security and device protection',
                    paragraphs: [
                      'On Android, iOS, and macOS, data is protected by the '
                          'operating system app sandbox and device encryption '
                          'where available. On Windows and Linux, data is '
                          'protected by your OS account and disk encryption if '
                          'you have enabled it. On the web, data is stored in '
                          'your browser\'s origin storage and protected by your '
                          'browser and device security.',
                      'Milestone 1 has no app-level encryption and no biometric or '
                          'PIN app lock. Anyone who can unlock your device and '
                          'open the app can view your Subscription data.',
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _PolicyCard(
                    title: 'Your choices',
                    paragraphs: [
                      'You can edit or delete any Subscription at any time, '
                          'disable reminders, change your Base Currency or theme, '
                          'and turn notification details on or off in Settings.',
                      'Deleting a Subscription removes it from your local database '
                          'and cancels its pending renewal reminders.',
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _PolicyCard(
                    title: 'Changes and contact',
                    paragraphs: [
                      'This policy may be updated as Subs List changes. The '
                          'effective date above shows when this version was last '
                          'updated.',
                      'For privacy questions or support, use the issue tracker at '
                          '$supportUrl.',
                    ],
                  ),
                  const SizedBox(height: 24),
                  CalmPrimaryButton(
                    key: const Key('privacy-back-to-app'),
                    label: 'Back to Subs List',
                    expand: true,
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/');
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Local-first · No accounts · No tracking',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: p.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.calm;

    return GlassCard(
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: p.onSurface,
              fontFamily: 'Jost',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          for (final paragraph in paragraphs) ...[
            Text(
              paragraph,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: p.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            if (paragraph != paragraphs.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
