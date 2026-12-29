import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/features/settings/domain/currency.dart';

void main() {
  test('finds ISO 4217 currencies by code', () {
    expect(CurrencyCatalog.find('USD')?.name, 'United States Dollar');
    expect(CurrencyCatalog.find('EUR')?.symbol, '€');
    expect(CurrencyCatalog.find('JPY')?.decimalDigits, 0);
    expect(CurrencyCatalog.find('KWD')?.decimalDigits, 3);
    expect(CurrencyCatalog.find('XCG')?.name, 'Caribbean Guilder');
    expect(CurrencyCatalog.find('ANG'), isNull);
    expect(CurrencyCatalog.find('NOT_A_CODE'), isNull);
  });

  test('searches currencies by code, name, and symbol', () {
    expect(
      CurrencyCatalog.search('jpy').map((currency) => currency.code),
      contains('JPY'),
    );
    expect(
      CurrencyCatalog.search('japanese yen').map((currency) => currency.code),
      contains('JPY'),
    );
    expect(
      CurrencyCatalog.search('€').map((currency) => currency.code),
      contains('EUR'),
    );
    expect(CurrencyCatalog.search('  euro  '), isNotEmpty);
    expect(CurrencyCatalog.search(''), hasLength(CurrencyCatalog.currencies.length));
  });

  test('defaults the currency from the device locale when available', () {
    expect(CurrencyCatalog.codeForLocale('en_US'), 'USD');
    expect(CurrencyCatalog.codeForLocale('en_GB'), 'GBP');
    expect(CurrencyCatalog.codeForLocale('ja_JP'), 'JPY');
  });

  test('resolves region-specific currencies including script subtags', () {
    expect(CurrencyCatalog.codeForLocale('es_CO'), 'COP');
    expect(CurrencyCatalog.codeForLocale('es_AR'), 'ARS');
    expect(CurrencyCatalog.codeForLocale('es_CL'), 'CLP');
    expect(CurrencyCatalog.codeForLocale('es_PE'), 'PEN');
    expect(CurrencyCatalog.codeForLocale('en_HK'), 'HKD');
    expect(CurrencyCatalog.codeForLocale('en_NG'), 'NGN');
    expect(CurrencyCatalog.codeForLocale('en_KE'), 'KES');
    expect(CurrencyCatalog.codeForLocale('en_PH'), 'PHP');
    expect(CurrencyCatalog.codeForLocale('zh_Hant_TW'), 'TWD');
    expect(CurrencyCatalog.codeForLocale('zh-Hant-HK'), 'HKD');
  });

  test('falls back to USD for unknown or unsupported locales', () {
    expect(CurrencyCatalog.codeForLocale('zz_ZZ'), 'USD');
    expect(CurrencyCatalog.codeForLocale(''), 'USD');
  });
}
