import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's bundled text fonts so widget tests lay text out with the
/// same metrics as the real app instead of the box-glyph test font, whose
/// characters are all a full em wide.
Future<void> loadBundledFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }

  await load('Jost', ['Jost-Medium.ttf', 'Jost-SemiBold.ttf']);
  await load('Instrument Sans', [
    'InstrumentSans-Regular.ttf',
    'InstrumentSans-Medium.ttf',
    'InstrumentSans-SemiBold.ttf',
  ]);
  await load('Spline Sans Mono', ['SplineSansMono-Medium.ttf']);
}
