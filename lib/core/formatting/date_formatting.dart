import 'package:intl/date_symbol_data_local.dart';

bool _initialized = false;

Future<void> ensureDateFormattingInitialized() async {
  if (_initialized) return;
  await initializeDateFormatting();
  _initialized = true;
}
