import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/widgets/feature_placeholder.dart';

class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      screenKey: Key('subscriptions-screen'),
      icon: Icons.subscriptions_outlined,
      title: 'Subscriptions',
      description: 'Your Subscriptions will be listed here.',
    );
  }
}
