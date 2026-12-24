import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/widgets/feature_placeholder.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      screenKey: Key('settings-screen'),
      icon: Icons.settings_outlined,
      title: 'Settings',
      description: 'Base Currency, theme, and reminder settings will live here.',
    );
  }
}
