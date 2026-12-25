import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:subs_list/features/settings/domain/currency.dart';

String formatMoney({
  required int minorUnits,
  required Currency currency,
  required String localeName,
}) {
  final scale = math.pow(10, currency.decimalDigits);
  final value = minorUnits / scale;
  return NumberFormat.currency(
    locale: localeName,
    name: currency.code,
    symbol: currency.symbol,
    decimalDigits: currency.decimalDigits,
  ).format(value);
}
