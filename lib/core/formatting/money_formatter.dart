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

String formatMinorUnitsForInput(int minorUnits, Currency currency) {
  final digits = currency.decimalDigits;
  if (digits == 0) return minorUnits.toString();

  final scale = math.pow(10, digits).toInt();
  final whole = minorUnits ~/ scale;
  final fraction = (minorUnits % scale).toString().padLeft(digits, '0');
  return '$whole.$fraction';
}
