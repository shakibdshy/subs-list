import 'package:intl/number_symbols_data.dart';

class Currency {
  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.decimalDigits,
  });

  final String code;
  final String name;
  final String symbol;
  final int decimalDigits;
}

abstract final class CurrencyCatalog {
  static const fallbackCode = 'USD';

  static const currencies = <Currency>[
    Currency(code: 'AED', name: 'UAE Dirham', symbol: 'د.إ', decimalDigits: 2),
    Currency(code: 'AFN', name: 'Afghan Afghani', symbol: '؋', decimalDigits: 2),
    Currency(code: 'ALL', name: 'Albanian Lek', symbol: 'L', decimalDigits: 2),
    Currency(code: 'AMD', name: 'Armenian Dram', symbol: '֏', decimalDigits: 2),
    Currency(
      code: 'ANG',
      name: 'Netherlands Antillean Guilder',
      symbol: 'ƒ',
      decimalDigits: 2,
    ),
    Currency(code: 'AOA', name: 'Angolan Kwanza', symbol: 'Kz', decimalDigits: 2),
    Currency(code: 'ARS', name: 'Argentine Peso', symbol: r'$', decimalDigits: 2),
    Currency(
      code: 'AUD',
      name: 'Australian Dollar',
      symbol: r'A$',
      decimalDigits: 2,
    ),
    Currency(code: 'AWG', name: 'Aruban Florin', symbol: 'ƒ', decimalDigits: 2),
    Currency(
      code: 'AZN',
      name: 'Azerbaijani Manat',
      symbol: '₼',
      decimalDigits: 2,
    ),
    Currency(
      code: 'BAM',
      name: 'Bosnia-Herzegovina Convertible Mark',
      symbol: 'KM',
      decimalDigits: 2,
    ),
    Currency(
      code: 'BBD',
      name: 'Barbadian Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'BDT',
      name: 'Bangladeshi Taka',
      symbol: '৳',
      decimalDigits: 2,
    ),
    Currency(code: 'BGN', name: 'Bulgarian Lev', symbol: 'лв', decimalDigits: 2),
    Currency(code: 'BHD', name: 'Bahraini Dinar', symbol: 'د.ب', decimalDigits: 3),
    Currency(
      code: 'BIF',
      name: 'Burundian Franc',
      symbol: 'FBu',
      decimalDigits: 0,
    ),
    Currency(
      code: 'BMD',
      name: 'Bermudan Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'BND',
      name: 'Brunei Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'BOB',
      name: 'Bolivian Boliviano',
      symbol: 'Bs.',
      decimalDigits: 2,
    ),
    Currency(code: 'BRL', name: 'Brazilian Real', symbol: r'R$', decimalDigits: 2),
    Currency(
      code: 'BSD',
      name: 'Bahamian Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'BTN',
      name: 'Bhutanese Ngultrum',
      symbol: 'Nu.',
      decimalDigits: 2,
    ),
    Currency(code: 'BWP', name: 'Botswana Pula', symbol: 'P', decimalDigits: 2),
    Currency(code: 'BYN', name: 'Belarusian Ruble', symbol: 'Br', decimalDigits: 2),
    Currency(
      code: 'BZD',
      name: 'Belize Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'CAD',
      name: 'Canadian Dollar',
      symbol: r'C$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'CDF',
      name: 'Congolese Franc',
      symbol: 'FC',
      decimalDigits: 2,
    ),
    Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF', decimalDigits: 2),
    Currency(
      code: 'CLP',
      name: 'Chilean Peso',
      symbol: r'$',
      decimalDigits: 0,
    ),
    Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '¥', decimalDigits: 2),
    Currency(
      code: 'COP',
      name: 'Colombian Peso',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'CRC',
      name: 'Costa Rican Colón',
      symbol: '₡',
      decimalDigits: 2,
    ),
    Currency(code: 'CUP', name: 'Cuban Peso', symbol: r'$', decimalDigits: 2),
    Currency(
      code: 'CVE',
      name: 'Cape Verdean Escudo',
      symbol: 'Esc',
      decimalDigits: 2,
    ),
    Currency(code: 'CZK', name: 'Czech Koruna', symbol: 'Kč', decimalDigits: 2),
    Currency(
      code: 'DJF',
      name: 'Djiboutian Franc',
      symbol: 'Fdj',
      decimalDigits: 0,
    ),
    Currency(code: 'DKK', name: 'Danish Krone', symbol: 'kr', decimalDigits: 2),
    Currency(
      code: 'DOP',
      name: 'Dominican Peso',
      symbol: r'RD$',
      decimalDigits: 2,
    ),
    Currency(code: 'DZD', name: 'Algerian Dinar', symbol: 'د.ج', decimalDigits: 2),
    Currency(code: 'EGP', name: 'Egyptian Pound', symbol: 'E£', decimalDigits: 2),
    Currency(
      code: 'ERN',
      name: 'Eritrean Nakfa',
      symbol: 'Nfk',
      decimalDigits: 2,
    ),
    Currency(
      code: 'ETB',
      name: 'Ethiopian Birr',
      symbol: 'Br',
      decimalDigits: 2,
    ),
    Currency(code: 'EUR', name: 'Euro', symbol: '€', decimalDigits: 2),
    Currency(
      code: 'FJD',
      name: 'Fijian Dollar',
      symbol: r'FJ$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'FKP',
      name: 'Falkland Islands Pound',
      symbol: '£',
      decimalDigits: 2,
    ),
    Currency(
      code: 'GBP',
      name: 'British Pound',
      symbol: '£',
      decimalDigits: 2,
    ),
    Currency(code: 'GEL', name: 'Georgian Lari', symbol: '₾', decimalDigits: 2),
    Currency(code: 'GHS', name: 'Ghanaian Cedi', symbol: '₵', decimalDigits: 2),
    Currency(
      code: 'GIP',
      name: 'Gibraltar Pound',
      symbol: '£',
      decimalDigits: 2,
    ),
    Currency(code: 'GMD', name: 'Gambian Dalasi', symbol: 'D', decimalDigits: 2),
    Currency(
      code: 'GNF',
      name: 'Guinean Franc',
      symbol: 'FG',
      decimalDigits: 0,
    ),
    Currency(
      code: 'GTQ',
      name: 'Guatemalan Quetzal',
      symbol: 'Q',
      decimalDigits: 2,
    ),
    Currency(
      code: 'GYD',
      name: 'Guyanaese Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'HKD',
      name: 'Hong Kong Dollar',
      symbol: r'HK$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'HNL',
      name: 'Honduran Lempira',
      symbol: 'L',
      decimalDigits: 2,
    ),
    Currency(
      code: 'HTG',
      name: 'Haitian Gourde',
      symbol: 'G',
      decimalDigits: 2,
    ),
    Currency(code: 'HUF', name: 'Hungarian Forint', symbol: 'Ft', decimalDigits: 2),
    Currency(
      code: 'IDR',
      name: 'Indonesian Rupiah',
      symbol: 'Rp',
      decimalDigits: 2,
    ),
    Currency(
      code: 'ILS',
      name: 'Israeli New Shekel',
      symbol: '₪',
      decimalDigits: 2,
    ),
    Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹', decimalDigits: 2),
    Currency(code: 'IQD', name: 'Iraqi Dinar', symbol: 'ع.د', decimalDigits: 3),
    Currency(code: 'IRR', name: 'Iranian Rial', symbol: '﷼', decimalDigits: 2),
    Currency(code: 'ISK', name: 'Icelandic Króna', symbol: 'kr', decimalDigits: 0),
    Currency(
      code: 'JMD',
      name: 'Jamaican Dollar',
      symbol: r'J$',
      decimalDigits: 2,
    ),
    Currency(code: 'JOD', name: 'Jordanian Dinar', symbol: 'د.ا', decimalDigits: 3),
    Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥', decimalDigits: 0),
    Currency(
      code: 'KES',
      name: 'Kenyan Shilling',
      symbol: 'KSh',
      decimalDigits: 2,
    ),
    Currency(
      code: 'KGS',
      name: 'Kyrgyzstani Som',
      symbol: 'som',
      decimalDigits: 2,
    ),
    Currency(
      code: 'KHR',
      name: 'Cambodian Riel',
      symbol: '៛',
      decimalDigits: 2,
    ),
    Currency(
      code: 'KMF',
      name: 'Comorian Franc',
      symbol: 'CF',
      decimalDigits: 0,
    ),
    Currency(
      code: 'KPW',
      name: 'North Korean Won',
      symbol: '₩',
      decimalDigits: 2,
    ),
    Currency(
      code: 'KRW',
      name: 'South Korean Won',
      symbol: '₩',
      decimalDigits: 0,
    ),
    Currency(code: 'KWD', name: 'Kuwaiti Dinar', symbol: 'د.ك', decimalDigits: 3),
    Currency(
      code: 'KYD',
      name: 'Cayman Islands Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'KZT',
      name: 'Kazakhstani Tenge',
      symbol: '₸',
      decimalDigits: 2,
    ),
    Currency(code: 'LAK', name: 'Lao Kip', symbol: '₭', decimalDigits: 2),
    Currency(
      code: 'LBP',
      name: 'Lebanese Pound',
      symbol: 'ل.ل',
      decimalDigits: 2,
    ),
    Currency(
      code: 'LKR',
      name: 'Sri Lankan Rupee',
      symbol: 'Rs',
      decimalDigits: 2,
    ),
    Currency(
      code: 'LRD',
      name: 'Liberian Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(code: 'LSL', name: 'Lesotho Loti', symbol: 'L', decimalDigits: 2),
    Currency(code: 'LYD', name: 'Libyan Dinar', symbol: 'ل.د', decimalDigits: 3),
    Currency(
      code: 'MAD',
      name: 'Moroccan Dirham',
      symbol: 'د.م.',
      decimalDigits: 2,
    ),
    Currency(code: 'MDL', name: 'Moldovan Leu', symbol: 'L', decimalDigits: 2),
    Currency(
      code: 'MGA',
      name: 'Malagasy Ariary',
      symbol: 'Ar',
      decimalDigits: 2,
    ),
    Currency(
      code: 'MKD',
      name: 'Macedonian Denar',
      symbol: 'ден',
      decimalDigits: 2,
    ),
    Currency(code: 'MMK', name: 'Myanmar Kyat', symbol: 'K', decimalDigits: 2),
    Currency(
      code: 'MNT',
      name: 'Mongolian Tögrög',
      symbol: '₮',
      decimalDigits: 2,
    ),
    Currency(
      code: 'MOP',
      name: 'Macanese Pataca',
      symbol: r'MOP$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'MRU',
      name: 'Mauritanian Ouguiya',
      symbol: 'UM',
      decimalDigits: 2,
    ),
    Currency(
      code: 'MUR',
      name: 'Mauritian Rupee',
      symbol: '₨',
      decimalDigits: 2,
    ),
    Currency(
      code: 'MVR',
      name: 'Maldivian Rufiyaa',
      symbol: 'Rf',
      decimalDigits: 2,
    ),
    Currency(
      code: 'MWK',
      name: 'Malawian Kwacha',
      symbol: 'MK',
      decimalDigits: 2,
    ),
    Currency(code: 'MXN', name: 'Mexican Peso', symbol: r'$', decimalDigits: 2),
    Currency(
      code: 'MYR',
      name: 'Malaysian Ringgit',
      symbol: 'RM',
      decimalDigits: 2,
    ),
    Currency(
      code: 'MZN',
      name: 'Mozambican Metical',
      symbol: 'MT',
      decimalDigits: 2,
    ),
    Currency(
      code: 'NAD',
      name: 'Namibian Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'NGN',
      name: 'Nigerian Naira',
      symbol: '₦',
      decimalDigits: 2,
    ),
    Currency(
      code: 'NIO',
      name: 'Nicaraguan Córdoba',
      symbol: r'C$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'NOK',
      name: 'Norwegian Krone',
      symbol: 'kr',
      decimalDigits: 2,
    ),
    Currency(
      code: 'NPR',
      name: 'Nepalese Rupee',
      symbol: '₨',
      decimalDigits: 2,
    ),
    Currency(
      code: 'NZD',
      name: 'New Zealand Dollar',
      symbol: r'NZ$',
      decimalDigits: 2,
    ),
    Currency(code: 'OMR', name: 'Omani Rial', symbol: 'ر.ع.', decimalDigits: 3),
    Currency(
      code: 'PAB',
      name: 'Panamanian Balboa',
      symbol: 'B/.',
      decimalDigits: 2,
    ),
    Currency(code: 'PEN', name: 'Peruvian Sol', symbol: 'S/', decimalDigits: 2),
    Currency(
      code: 'PGK',
      name: 'Papua New Guinean Kina',
      symbol: 'K',
      decimalDigits: 2,
    ),
    Currency(
      code: 'PHP',
      name: 'Philippine Peso',
      symbol: '₱',
      decimalDigits: 2,
    ),
    Currency(
      code: 'PKR',
      name: 'Pakistani Rupee',
      symbol: '₨',
      decimalDigits: 2,
    ),
    Currency(code: 'PLN', name: 'Polish Złoty', symbol: 'zł', decimalDigits: 2),
    Currency(
      code: 'PYG',
      name: 'Paraguayan Guaraní',
      symbol: '₲',
      decimalDigits: 0,
    ),
    Currency(code: 'QAR', name: 'Qatari Riyal', symbol: 'ر.ق', decimalDigits: 2),
    Currency(code: 'RON', name: 'Romanian Leu', symbol: 'lei', decimalDigits: 2),
    Currency(code: 'RSD', name: 'Serbian Dinar', symbol: 'дин', decimalDigits: 2),
    Currency(code: 'RUB', name: 'Russian Ruble', symbol: '₽', decimalDigits: 2),
    Currency(
      code: 'RWF',
      name: 'Rwandan Franc',
      symbol: 'FRw',
      decimalDigits: 0,
    ),
    Currency(code: 'SAR', name: 'Saudi Riyal', symbol: 'ر.س', decimalDigits: 2),
    Currency(
      code: 'SBD',
      name: 'Solomon Islands Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'SCR',
      name: 'Seychellois Rupee',
      symbol: '₨',
      decimalDigits: 2,
    ),
    Currency(
      code: 'SDG',
      name: 'Sudanese Pound',
      symbol: 'ج.س.',
      decimalDigits: 2,
    ),
    Currency(code: 'SEK', name: 'Swedish Krona', symbol: 'kr', decimalDigits: 2),
    Currency(
      code: 'SGD',
      name: 'Singapore Dollar',
      symbol: r'S$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'SHP',
      name: 'Saint Helena Pound',
      symbol: '£',
      decimalDigits: 2,
    ),
    Currency(
      code: 'SLE',
      name: 'Sierra Leonean Leone',
      symbol: 'Le',
      decimalDigits: 2,
    ),
    Currency(
      code: 'SOS',
      name: 'Somali Shilling',
      symbol: 'Sh',
      decimalDigits: 2,
    ),
    Currency(
      code: 'SRD',
      name: 'Surinamese Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'SSP',
      name: 'South Sudanese Pound',
      symbol: '£',
      decimalDigits: 2,
    ),
    Currency(
      code: 'STN',
      name: 'São Tomé and Príncipe Dobra',
      symbol: 'Db',
      decimalDigits: 2,
    ),
    Currency(code: 'SYP', name: 'Syrian Pound', symbol: 'ل.س', decimalDigits: 2),
    Currency(
      code: 'SZL',
      name: 'Eswatini Lilangeni',
      symbol: 'E',
      decimalDigits: 2,
    ),
    Currency(code: 'THB', name: 'Thai Baht', symbol: '฿', decimalDigits: 2),
    Currency(
      code: 'TJS',
      name: 'Tajikistani Somoni',
      symbol: 'ЅМ',
      decimalDigits: 2,
    ),
    Currency(
      code: 'TMT',
      name: 'Turkmenistani Manat',
      symbol: 'm',
      decimalDigits: 2,
    ),
    Currency(code: 'TND', name: 'Tunisian Dinar', symbol: 'د.ت', decimalDigits: 3),
    Currency(
      code: 'TOP',
      name: "Tongan Paʻanga",
      symbol: r'T$',
      decimalDigits: 2,
    ),
    Currency(code: 'TRY', name: 'Turkish Lira', symbol: '₺', decimalDigits: 2),
    Currency(
      code: 'TTD',
      name: 'Trinidad and Tobago Dollar',
      symbol: r'TT$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'TWD',
      name: 'New Taiwan Dollar',
      symbol: r'NT$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'TZS',
      name: 'Tanzanian Shilling',
      symbol: 'TSh',
      decimalDigits: 2,
    ),
    Currency(
      code: 'UAH',
      name: 'Ukrainian Hryvnia',
      symbol: '₴',
      decimalDigits: 2,
    ),
    Currency(
      code: 'UGX',
      name: 'Ugandan Shilling',
      symbol: 'USh',
      decimalDigits: 0,
    ),
    Currency(
      code: 'USD',
      name: 'United States Dollar',
      symbol: r'$',
      decimalDigits: 2,
    ),
    Currency(code: 'UYU', name: 'Uruguayan Peso', symbol: r'$', decimalDigits: 2),
    Currency(
      code: 'UZS',
      name: 'Uzbekistani Som',
      symbol: "so'm",
      decimalDigits: 2,
    ),
    Currency(
      code: 'VES',
      name: 'Venezuelan Bolívar',
      symbol: 'Bs.',
      decimalDigits: 2,
    ),
    Currency(
      code: 'VND',
      name: 'Vietnamese Đồng',
      symbol: '₫',
      decimalDigits: 0,
    ),
    Currency(code: 'VUV', name: 'Vanuatu Vatu', symbol: 'VT', decimalDigits: 0),
    Currency(code: 'WST', name: 'Samoan Tala', symbol: 'T', decimalDigits: 2),
    Currency(
      code: 'XAF',
      name: 'Central African CFA Franc',
      symbol: 'FCFA',
      decimalDigits: 0,
    ),
    Currency(
      code: 'XCD',
      name: 'East Caribbean Dollar',
      symbol: r'EC$',
      decimalDigits: 2,
    ),
    Currency(
      code: 'XOF',
      name: 'West African CFA Franc',
      symbol: 'CFA',
      decimalDigits: 0,
    ),
    Currency(code: 'XPF', name: 'CFP Franc', symbol: '₣', decimalDigits: 0),
    Currency(code: 'YER', name: 'Yemeni Rial', symbol: '﷼', decimalDigits: 2),
    Currency(
      code: 'ZAR',
      name: 'South African Rand',
      symbol: 'R',
      decimalDigits: 2,
    ),
    Currency(
      code: 'ZMW',
      name: 'Zambian Kwacha',
      symbol: 'ZK',
      decimalDigits: 2,
    ),
    Currency(
      code: 'ZWG',
      name: 'Zimbabwe Gold',
      symbol: 'ZiG',
      decimalDigits: 2,
    ),
  ];

  static final Map<String, Currency> _byCode = {
    for (final currency in currencies) currency.code: currency,
  };

  static Currency? find(String code) => _byCode[code.toUpperCase()];

  static Currency byCode(String code) {
    return find(code) ?? _byCode[fallbackCode]!;
  }

  static List<Currency> search(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return currencies;

    return currencies
        .where(
          (currency) =>
              currency.code.toLowerCase().contains(normalized) ||
              currency.name.toLowerCase().contains(normalized) ||
              currency.symbol.toLowerCase().contains(normalized),
        )
        .toList(growable: false);
  }

  static String codeForLocale(String localeName) {
    final normalized = localeName.trim().replaceAll('-', '_');
    if (normalized.isEmpty) return fallbackCode;

    final languageCode = normalized.split('_').first;
    final symbols =
        numberFormatSymbols[normalized] ??
        numberFormatSymbols[languageCode];
    final code = symbols?.DEF_CURRENCY_CODE.toUpperCase();

    if (code == null || !_byCode.containsKey(code)) return fallbackCode;
    return code;
  }
}
