import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/widgets/feature_placeholder.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      screenKey: Key('home-screen'),
      icon: Icons.home_outlined,
      title: 'Home',
      description:
          'Your Monthly Total, Yearly Total, and upcoming renewals will appear here.',
    );
  }
}
