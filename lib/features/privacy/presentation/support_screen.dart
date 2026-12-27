import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';

abstract final class AppSupport {
  static const email = 'shakibdshy@gmail.com';
  static const profileUrl = 'https://github.com/shakibdshy';
  static const publicUrl = 'https://subs-list.pages.dev/support';
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.calm;
    final canGoBack = context.canPop();

    return AmbientBackdrop(
      child: Scaffold(
        key: const Key('support-screen'),
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: canGoBack
              ? null
              : IconButton(
                  key: const Key('support-open-app-button'),
                  tooltip: 'Open Subs List',
                  icon: const Icon(AppIcons.home),
                  onPressed: () => context.go('/'),
                ),
          title: const Text('Support'),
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
                    radius: 16,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subs List Support',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: p.onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Need help using Subs List, found a bug, or have a '
                          'privacy question? Reach the developer using the '
                          'contact details below.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: p.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: 16,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Email',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: p.onSurface,
                            fontFamily: 'Jost',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SelectableText(
                          AppSupport.email,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: p.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: p.outlineVariant.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'GitHub',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: p.onSurface,
                            fontFamily: 'Jost',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SelectableText(
                          AppSupport.profileUrl,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: p.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: 16,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(AppIcons.info, size: 20, color: p.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'For details on local-only storage, notifications, '
                            'and data protection, review the privacy policy in '
                            'Settings or at '
                            'https://subs-list.pages.dev/privacy.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  CalmPrimaryButton(
                    key: const Key('support-back-to-app'),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
