import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    final canGoBack = context.canPop();

    return Scaffold(
      key: const Key('support-screen'),
      appBar: AppBar(
        leading: canGoBack
            ? null
            : IconButton(
                key: const Key('support-open-app-button'),
                tooltip: 'Open Subs List',
                icon: const Icon(Icons.home_outlined),
                onPressed: () => context.go('/'),
              ),
        title: const Text('Support'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              children: [
                Text('Subs List Support', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text(
                  'Need help using Subs List, found a bug, or have a privacy '
                  'question? Reach the developer using the contact details '
                  'below.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Email', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        const SelectableText(AppSupport.email),
                        const SizedBox(height: 16),
                        Text('GitHub', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        const SelectableText(AppSupport.profileUrl),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'For details on local-only storage, notifications, and data '
                  'protection, review the privacy policy in Settings or at '
                  'https://subs-list.pages.dev/privacy.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                FilledButton.tonal(
                  key: const Key('support-back-to-app'),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                  child: const Text('Back to Subs List'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
