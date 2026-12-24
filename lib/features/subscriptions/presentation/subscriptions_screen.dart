import 'package:material_ui/material_ui.dart';

class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SubscriptionsPlaceholder();
  }
}

class _SubscriptionsPlaceholder extends StatelessWidget {
  const _SubscriptionsPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      key: const Key('subscriptions-screen'),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.subscriptions_outlined,
            size: 32,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text('Subscriptions', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Your Subscriptions will be listed here.',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
