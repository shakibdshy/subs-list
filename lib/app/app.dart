import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/router.dart';
import 'package:subs_list/app/theme.dart';

class SubsListApp extends ConsumerWidget {
  const SubsListApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Subs List',
      debugShowCheckedModeBanner: false,
      theme: SubsListTheme.light,
      darkTheme: SubsListTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
