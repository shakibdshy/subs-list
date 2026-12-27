import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/app.dart';
import 'package:subs_list/core/formatting/date_formatting.dart';

/// The bundled fonts ship with license texts that must be shown in-app
/// (SIL OFL 1.1 requires redistribution to include the license).
const _fontLicenses = <(String, String)>[
  ('Jost', 'assets/fonts/licenses/Jost-OFL.txt'),
  ('Instrument Sans', 'assets/fonts/licenses/InstrumentSans-OFL.txt'),
  ('Spline Sans Mono', 'assets/fonts/licenses/SplineSansMono-OFL.txt'),
  ('Material Symbols Outlined', 'assets/fonts/licenses/MaterialSymbols-LICENSE.txt'),
];

Future<void> _registerFontLicenses() async {
  for (final (family, asset) in _fontLicenses) {
    final text = await rootBundle.loadString(asset);
    LicenseRegistry.addLicense(
      () => Stream<LicenseEntry>.value(
        LicenseEntryWithLineBreaks([family], text),
      ),
    );
  }
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ensureDateFormattingInitialized();
  unawaited(_registerFontLicenses());

  if (kIsWeb) {
    usePathUrlStrategy();
  }

  runApp(const ProviderScope(child: SubsListApp()));
}
