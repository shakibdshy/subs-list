import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/theme.dart';
import 'package:subs_list/core/errors/app_errors.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';

class AppLoadingScreen extends StatelessWidget {
  const AppLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final splashColor = theme.brightness == Brightness.dark
        ? SubsListTheme.splashDark
        : SubsListTheme.splashLight;

    return Scaffold(
      key: const Key('app-loading-screen'),
      backgroundColor: splashColor,
      body: Center(
        child: Semantics(
          label: 'Loading Subs List',
          liveRegion: true,
          container: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Builder(
                  builder: (context) {
                    final cacheSize =
                        (112 * MediaQuery.devicePixelRatioOf(context)).round();
                    return Image.asset(
                      'assets/branding/splash_logo.png',
                      width: 112,
                      height: 112,
                      cacheWidth: cacheSize,
                      cacheHeight: cacheSize,
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Subs List',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const ExcludeSemantics(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppLoadErrorScreen extends StatelessWidget {
  const AppLoadErrorScreen({required this.onRetry, this.error, super.key});

  final VoidCallback onRetry;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final isStorageUnavailable = error is StorageUnavailableException;
    final diagnostic = isStorageUnavailable
        ? 'Storage error: browser storage unavailable.'
        : 'Startup error (${error.runtimeType}).';

    return Scaffold(
      key: const Key('app-error-screen'),
      body: Center(
        child: LoadErrorView(
          title: isStorageUnavailable
              ? 'Storage is unavailable'
              : "Subs List couldn't load your data.",
          message: isStorageUnavailable
              ? 'Subs List needs browser storage to save your Subscriptions. '
                    'Enable site storage or leave private browsing, then retry.\n\n'
                    '$diagnostic'
              : 'Your data has not been changed. Check available storage and '
                    'try again.\n\n'
                    '$diagnostic',
          onRetry: onRetry,
        ),
      ),
    );
  }
}
