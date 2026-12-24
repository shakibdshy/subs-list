import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';

class AppLoadingScreen extends StatelessWidget {
  const AppLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: Key('app-loading-screen'),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class AppLoadErrorScreen extends StatelessWidget {
  const AppLoadErrorScreen({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('app-error-screen'),
      body: Center(child: LoadErrorView(onRetry: onRetry)),
    );
  }
}
