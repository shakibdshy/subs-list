import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/app.dart';
import 'package:subs_list/core/formatting/date_formatting.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ensureDateFormattingInitialized();

  if (kIsWeb) {
    usePathUrlStrategy();
  }

  runApp(const ProviderScope(child: SubsListApp()));
}
