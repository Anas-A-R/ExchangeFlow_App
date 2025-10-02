import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/currency.dart';

class CurrencyService {
  static const String _baseUrl = 'https://api.exchangerate-api.com/v4/latest';
  static const String _fallbackUrl = 'https://api.fxratesapi.com/latest';

  static final Map<String, Currency> _cachedRates = {};
  static DateTime? _lastUpdate;
  static const Duration _cacheDuration = Duration(hours: 1);

  // Comprehensive list of world currencies with accurate details
  static const List<Currency> _popularCurrencies = [
    // Major Global Currencies
    Currency(
      code: 'USD',
      name: 'US Dollar',
      symbol: '\$',
      flag: '🇺🇸',
      rate: 1.0,
    ),
    Currency(code: 'EUR', name: 'Euro', symbol: '€', flag: '🇪🇺', rate: 0.85),
    Currency(
      code: 'GBP',
      name: 'British Pound Sterling',
      symbol: '£',
      flag: '🇬🇧',
      rate: 0.73,
    ),
    Currency(
      code: 'JPY',
      name: 'Japanese Yen',
      symbol: '¥',
      flag: '🇯🇵',
      rate: 110.0,
    ),
    Currency(
      code: 'CHF',
      name: 'Swiss Franc',
      symbol: 'CHF',
      flag: '🇨🇭',
      rate: 0.92,
    ),
    Currency(
      code: 'CAD',
      name: 'Canadian Dollar',
      symbol: 'C\$',
      flag: '🇨🇦',
      rate: 1.25,
    ),
    Currency(
      code: 'AUD',
      name: 'Australian Dollar',
      symbol: 'A\$',
      flag: '🇦🇺',
      rate: 1.35,
    ),
    Currency(
      code: 'NZD',
      name: 'New Zealand Dollar',
      symbol: 'NZ\$',
      flag: '🇳🇿',
      rate: 1.45,
    ),

    // Asian Currencies
    Currency(
      code: 'CNY',
      name: 'Chinese Yuan',
      symbol: '¥',
      flag: '🇨🇳',
      rate: 6.45,
    ),
    Currency(
      code: 'KRW',
      name: 'South Korean Won',
      symbol: '₩',
      flag: '🇰🇷',
      rate: 1200.0,
    ),
    Currency(
      code: 'SGD',
      name: 'Singapore Dollar',
      symbol: 'S\$',
      flag: '🇸🇬',
      rate: 1.35,
    ),
    Currency(
      code: 'HKD',
      name: 'Hong Kong Dollar',
      symbol: 'HK\$',
      flag: '🇭🇰',
      rate: 7.8,
    ),
    Currency(
      code: 'TWD',
      name: 'Taiwan Dollar',
      symbol: 'NT\$',
      flag: '🇹🇼',
      rate: 28.5,
    ),
    Currency(
      code: 'THB',
      name: 'Thai Baht',
      symbol: '฿',
      flag: '🇹🇭',
      rate: 32.5,
    ),
    Currency(
      code: 'MYR',
      name: 'Malaysian Ringgit',
      symbol: 'RM',
      flag: '🇲🇾',
      rate: 4.2,
    ),
    Currency(
      code: 'IDR',
      name: 'Indonesian Rupiah',
      symbol: 'Rp',
      flag: '🇮🇩',
      rate: 14500.0,
    ),
    Currency(
      code: 'PHP',
      name: 'Philippine Peso',
      symbol: '₱',
      flag: '🇵🇭',
      rate: 50.0,
    ),
    Currency(
      code: 'VND',
      name: 'Vietnamese Dong',
      symbol: '₫',
      flag: '🇻🇳',
      rate: 23000.0,
    ),
    Currency(
      code: 'INR',
      name: 'Indian Rupee',
      symbol: '₹',
      flag: '🇮🇳',
      rate: 75.0,
    ),
    Currency(
      code: 'PKR',
      name: 'Pakistani Rupee',
      symbol: '₨',
      flag: '🇵🇰',
      rate: 170.0,
    ),
    Currency(
      code: 'BDT',
      name: 'Bangladeshi Taka',
      symbol: '৳',
      flag: '🇧🇩',
      rate: 85.0,
    ),
    Currency(
      code: 'LKR',
      name: 'Sri Lankan Rupee',
      symbol: '₨',
      flag: '🇱🇰',
      rate: 200.0,
    ),
    Currency(
      code: 'NPR',
      name: 'Nepalese Rupee',
      symbol: '₨',
      flag: '🇳🇵',
      rate: 120.0,
    ),
    Currency(
      code: 'MMK',
      name: 'Myanmar Kyat',
      symbol: 'K',
      flag: '🇲🇲',
      rate: 1500.0,
    ),
    Currency(
      code: 'KHR',
      name: 'Cambodian Riel',
      symbol: '៛',
      flag: '🇰🇭',
      rate: 4000.0,
    ),
    Currency(
      code: 'LAK',
      name: 'Lao Kip',
      symbol: '₭',
      flag: '🇱🇦',
      rate: 8500.0,
    ),
    Currency(
      code: 'BND',
      name: 'Brunei Dollar',
      symbol: 'B\$',
      flag: '🇧🇳',
      rate: 1.35,
    ),
    Currency(
      code: 'MOP',
      name: 'Macanese Pataca',
      symbol: 'MOP\$',
      flag: '🇲🇴',
      rate: 8.0,
    ),
    Currency(
      code: 'MNT',
      name: 'Mongolian Tugrik',
      symbol: '₮',
      flag: '🇲🇳',
      rate: 2850.0,
    ),
    Currency(
      code: 'KPW',
      name: 'North Korean Won',
      symbol: '₩',
      flag: '🇰🇵',
      rate: 900.0,
    ),
    Currency(
      code: 'BTN',
      name: 'Bhutanese Ngultrum',
      symbol: 'Nu.',
      flag: '🇧🇹',
      rate: 75.0,
    ),
    Currency(
      code: 'MVR',
      name: 'Maldivian Rufiyaa',
      symbol: 'Rf',
      flag: '🇲🇻',
      rate: 15.4,
    ),

    // European Currencies
    Currency(
      code: 'SEK',
      name: 'Swedish Krona',
      symbol: 'kr',
      flag: '🇸🇪',
      rate: 8.5,
    ),
    Currency(
      code: 'NOK',
      name: 'Norwegian Krone',
      symbol: 'kr',
      flag: '🇳🇴',
      rate: 8.8,
    ),
    Currency(
      code: 'DKK',
      name: 'Danish Krone',
      symbol: 'kr',
      flag: '🇩🇰',
      rate: 6.3,
    ),
    Currency(
      code: 'ISK',
      name: 'Icelandic Krona',
      symbol: 'kr',
      flag: '🇮🇸',
      rate: 130.0,
    ),
    Currency(
      code: 'PLN',
      name: 'Polish Zloty',
      symbol: 'zł',
      flag: '🇵🇱',
      rate: 3.8,
    ),
    Currency(
      code: 'CZK',
      name: 'Czech Koruna',
      symbol: 'Kč',
      flag: '🇨🇿',
      rate: 21.5,
    ),
    Currency(
      code: 'HUF',
      name: 'Hungarian Forint',
      symbol: 'Ft',
      flag: '🇭🇺',
      rate: 320.0,
    ),
    Currency(
      code: 'RON',
      name: 'Romanian Leu',
      symbol: 'lei',
      flag: '🇷🇴',
      rate: 4.2,
    ),
    Currency(
      code: 'BGN',
      name: 'Bulgarian Lev',
      symbol: 'лв',
      flag: '🇧🇬',
      rate: 1.66,
    ),
    Currency(
      code: 'HRK',
      name: 'Croatian Kuna',
      symbol: 'kn',
      flag: '🇭🇷',
      rate: 6.5,
    ),
    Currency(
      code: 'RSD',
      name: 'Serbian Dinar',
      symbol: 'дин',
      flag: '🇷🇸',
      rate: 100.0,
    ),
    Currency(
      code: 'BAM',
      name: 'Bosnia-Herzegovina Mark',
      symbol: 'KM',
      flag: '🇧🇦',
      rate: 1.66,
    ),
    Currency(
      code: 'MKD',
      name: 'Macedonian Denar',
      symbol: 'ден',
      flag: '🇲🇰',
      rate: 52.0,
    ),
    Currency(
      code: 'ALL',
      name: 'Albanian Lek',
      symbol: 'L',
      flag: '🇦🇱',
      rate: 95.0,
    ),
    Currency(
      code: 'MDL',
      name: 'Moldovan Leu',
      symbol: 'L',
      flag: '🇲🇩',
      rate: 17.5,
    ),
    Currency(
      code: 'UAH',
      name: 'Ukrainian Hryvnia',
      symbol: '₴',
      flag: '🇺🇦',
      rate: 28.0,
    ),
    Currency(
      code: 'BYN',
      name: 'Belarusian Ruble',
      symbol: 'Br',
      flag: '🇧🇾',
      rate: 2.5,
    ),
    Currency(
      code: 'RUB',
      name: 'Russian Ruble',
      symbol: '₽',
      flag: '🇷🇺',
      rate: 75.0,
    ),
    Currency(
      code: 'KZT',
      name: 'Kazakhstani Tenge',
      symbol: '₸',
      flag: '🇰🇿',
      rate: 420.0,
    ),
    Currency(
      code: 'UZS',
      name: 'Uzbekistani Som',
      symbol: 'лв',
      flag: '🇺🇿',
      rate: 10500.0,
    ),
    Currency(
      code: 'KGS',
      name: 'Kyrgyzstani Som',
      symbol: 'лв',
      flag: '🇰🇬',
      rate: 78.0,
    ),
    Currency(
      code: 'TJS',
      name: 'Tajikistani Somoni',
      symbol: 'SM',
      flag: '🇹🇯',
      rate: 9.5,
    ),
    Currency(
      code: 'TMT',
      name: 'Turkmenistani Manat',
      symbol: 'T',
      flag: '🇹🇲',
      rate: 3.5,
    ),
    Currency(
      code: 'AMD',
      name: 'Armenian Dram',
      symbol: '֏',
      flag: '🇦🇲',
      rate: 400.0,
    ),
    Currency(
      code: 'AZN',
      name: 'Azerbaijani Manat',
      symbol: '₼',
      flag: '🇦🇿',
      rate: 1.7,
    ),
    Currency(
      code: 'GEL',
      name: 'Georgian Lari',
      symbol: '₾',
      flag: '🇬🇪',
      rate: 2.6,
    ),

    // Middle East & North Africa
    Currency(
      code: 'TRY',
      name: 'Turkish Lira',
      symbol: '₺',
      flag: '🇹🇷',
      rate: 8.5,
    ),
    Currency(
      code: 'ILS',
      name: 'Israeli Shekel',
      symbol: '₪',
      flag: '🇮🇱',
      rate: 3.2,
    ),
    Currency(
      code: 'JOD',
      name: 'Jordanian Dinar',
      symbol: 'د.ا',
      flag: '🇯🇴',
      rate: 0.71,
    ),
    Currency(
      code: 'LBP',
      name: 'Lebanese Pound',
      symbol: 'ل.ل',
      flag: '🇱🇧',
      rate: 1500.0,
    ),
    Currency(
      code: 'SYP',
      name: 'Syrian Pound',
      symbol: '£',
      flag: '🇸🇾',
      rate: 2500.0,
    ),
    Currency(
      code: 'IQD',
      name: 'Iraqi Dinar',
      symbol: 'د.ع',
      flag: '🇮🇶',
      rate: 1460.0,
    ),
    Currency(
      code: 'IRR',
      name: 'Iranian Rial',
      symbol: '﷼',
      flag: '🇮🇷',
      rate: 42000.0,
    ),
    Currency(
      code: 'AFN',
      name: 'Afghan Afghani',
      symbol: '؋',
      flag: '🇦🇫',
      rate: 70.0,
    ),
    Currency(
      code: 'SAR',
      name: 'Saudi Riyal',
      symbol: '﷼',
      flag: '🇸🇦',
      rate: 3.75,
    ),
    Currency(
      code: 'AED',
      name: 'UAE Dirham',
      symbol: 'د.إ',
      flag: '🇦🇪',
      rate: 3.67,
    ),
    Currency(
      code: 'QAR',
      name: 'Qatari Riyal',
      symbol: '﷼',
      flag: '🇶🇦',
      rate: 3.64,
    ),
    Currency(
      code: 'KWD',
      name: 'Kuwaiti Dinar',
      symbol: 'د.ك',
      flag: '🇰🇼',
      rate: 0.30,
    ),
    Currency(
      code: 'BHD',
      name: 'Bahraini Dinar',
      symbol: 'د.ب',
      flag: '🇧🇭',
      rate: 0.38,
    ),
    Currency(
      code: 'OMR',
      name: 'Omani Rial',
      symbol: '﷼',
      flag: '🇴🇲',
      rate: 0.38,
    ),
    Currency(
      code: 'YER',
      name: 'Yemeni Rial',
      symbol: '﷼',
      flag: '🇾🇪',
      rate: 250.0,
    ),
    Currency(
      code: 'EGP',
      name: 'Egyptian Pound',
      symbol: '£',
      flag: '🇪🇬',
      rate: 16.0,
    ),
    Currency(
      code: 'LYD',
      name: 'Libyan Dinar',
      symbol: 'ل.د',
      flag: '🇱🇾',
      rate: 4.8,
    ),
    Currency(
      code: 'TND',
      name: 'Tunisian Dinar',
      symbol: 'د.ت',
      flag: '🇹🇳',
      rate: 2.8,
    ),
    Currency(
      code: 'DZD',
      name: 'Algerian Dinar',
      symbol: 'د.ج',
      flag: '🇩🇿',
      rate: 135.0,
    ),
    Currency(
      code: 'MAD',
      name: 'Moroccan Dirham',
      symbol: 'د.م.',
      flag: '🇲🇦',
      rate: 9.2,
    ),
    Currency(
      code: 'SDG',
      name: 'Sudanese Pound',
      symbol: 'ج.س.',
      flag: '🇸🇩',
      rate: 55.0,
    ),
    Currency(
      code: 'ETB',
      name: 'Ethiopian Birr',
      symbol: 'Br',
      flag: '🇪🇹',
      rate: 45.0,
    ),
    Currency(
      code: 'SOS',
      name: 'Somali Shilling',
      symbol: 'S',
      flag: '🇸🇴',
      rate: 580.0,
    ),
    Currency(
      code: 'KES',
      name: 'Kenyan Shilling',
      symbol: 'KSh',
      flag: '🇰🇪',
      rate: 110.0,
    ),
    Currency(
      code: 'UGX',
      name: 'Ugandan Shilling',
      symbol: 'USh',
      flag: '🇺🇬',
      rate: 3600.0,
    ),
    Currency(
      code: 'TZS',
      name: 'Tanzanian Shilling',
      symbol: 'TSh',
      flag: '🇹🇿',
      rate: 2300.0,
    ),
    Currency(
      code: 'RWF',
      name: 'Rwandan Franc',
      symbol: 'RF',
      flag: '🇷🇼',
      rate: 1000.0,
    ),
    Currency(
      code: 'BIF',
      name: 'Burundian Franc',
      symbol: 'FBu',
      flag: '🇧🇮',
      rate: 2000.0,
    ),
    Currency(
      code: 'DJF',
      name: 'Djiboutian Franc',
      symbol: 'Fdj',
      flag: '🇩🇯',
      rate: 178.0,
    ),
    Currency(
      code: 'ERN',
      name: 'Eritrean Nakfa',
      symbol: 'Nfk',
      flag: '🇪🇷',
      rate: 15.0,
    ),
    Currency(
      code: 'SSP',
      name: 'South Sudanese Pound',
      symbol: '£',
      flag: '🇸🇸',
      rate: 130.0,
    ),

    // African Currencies
    Currency(
      code: 'ZAR',
      name: 'South African Rand',
      symbol: 'R',
      flag: '🇿🇦',
      rate: 14.5,
    ),
    Currency(
      code: 'NAD',
      name: 'Namibian Dollar',
      symbol: 'N\$',
      flag: '🇳🇦',
      rate: 14.5,
    ),
    Currency(
      code: 'BWP',
      name: 'Botswana Pula',
      symbol: 'P',
      flag: '🇧🇼',
      rate: 12.8,
    ),
    Currency(
      code: 'SZL',
      name: 'Swazi Lilangeni',
      symbol: 'L',
      flag: '🇸🇿',
      rate: 14.5,
    ),
    Currency(
      code: 'LSL',
      name: 'Lesotho Loti',
      symbol: 'L',
      flag: '🇱🇸',
      rate: 14.5,
    ),
    Currency(
      code: 'ZMW',
      name: 'Zambian Kwacha',
      symbol: 'ZK',
      flag: '🇿🇲',
      rate: 18.0,
    ),
    Currency(
      code: 'ZWL',
      name: 'Zimbabwean Dollar',
      symbol: 'Z\$',
      flag: '🇿🇼',
      rate: 25.0,
    ),
    Currency(
      code: 'MWK',
      name: 'Malawian Kwacha',
      symbol: 'MK',
      flag: '🇲🇼',
      rate: 820.0,
    ),
    Currency(
      code: 'MZN',
      name: 'Mozambican Metical',
      symbol: 'MT',
      flag: '🇲🇿',
      rate: 60.0,
    ),
    Currency(
      code: 'MGA',
      name: 'Malagasy Ariary',
      symbol: 'Ar',
      flag: '🇲🇬',
      rate: 4000.0,
    ),
    Currency(
      code: 'MUR',
      name: 'Mauritian Rupee',
      symbol: '₨',
      flag: '🇲🇺',
      rate: 42.0,
    ),
    Currency(
      code: 'SCR',
      name: 'Seychellois Rupee',
      symbol: '₨',
      flag: '🇸🇨',
      rate: 13.5,
    ),
    Currency(
      code: 'KMF',
      name: 'Comorian Franc',
      symbol: 'CF',
      flag: '🇰🇲',
      rate: 450.0,
    ),
    Currency(
      code: 'AOA',
      name: 'Angolan Kwanza',
      symbol: 'Kz',
      flag: '🇦🇴',
      rate: 420.0,
    ),
    Currency(
      code: 'CDF',
      name: 'Congolese Franc',
      symbol: 'FC',
      flag: '🇨🇩',
      rate: 2000.0,
    ),
    Currency(
      code: 'XAF',
      name: 'Central African CFA Franc',
      symbol: 'FCFA',
      flag: '🇨🇲',
      rate: 550.0,
    ),
    Currency(
      code: 'XOF',
      name: 'West African CFA Franc',
      symbol: 'CFA',
      flag: '🇸🇳',
      rate: 550.0,
    ),
    Currency(
      code: 'GMD',
      name: 'Gambian Dalasi',
      symbol: 'D',
      flag: '🇬🇲',
      rate: 52.0,
    ),
    Currency(
      code: 'GHS',
      name: 'Ghanaian Cedi',
      symbol: '₵',
      flag: '🇬🇭',
      rate: 6.0,
    ),
    Currency(
      code: 'NGN',
      name: 'Nigerian Naira',
      symbol: '₦',
      flag: '🇳🇬',
      rate: 420.0,
    ),
    Currency(
      code: 'LRD',
      name: 'Liberian Dollar',
      symbol: 'L\$',
      flag: '🇱🇷',
      rate: 155.0,
    ),
    Currency(
      code: 'SLE',
      name: 'Sierra Leonean Leone',
      symbol: 'Le',
      flag: '🇸🇱',
      rate: 18000.0,
    ),
    Currency(
      code: 'GNF',
      name: 'Guinean Franc',
      symbol: 'FG',
      flag: '🇬🇳',
      rate: 8500.0,
    ),
    Currency(
      code: 'CVE',
      name: 'Cape Verdean Escudo',
      symbol: '\$',
      flag: '🇨🇻',
      rate: 95.0,
    ),
    Currency(
      code: 'STN',
      name: 'São Tomé and Príncipe Dobra',
      symbol: 'Db',
      flag: '🇸🇹',
      rate: 21.0,
    ),
    Currency(
      code: 'XPF',
      name: 'CFP Franc',
      symbol: '₣',
      flag: '🇵🇫',
      rate: 95.0,
    ),

    // Americas
    Currency(
      code: 'MXN',
      name: 'Mexican Peso',
      symbol: '\$',
      flag: '🇲🇽',
      rate: 20.0,
    ),
    Currency(
      code: 'BRL',
      name: 'Brazilian Real',
      symbol: 'R\$',
      flag: '🇧🇷',
      rate: 5.5,
    ),
    Currency(
      code: 'ARS',
      name: 'Argentine Peso',
      symbol: '\$',
      flag: '🇦🇷',
      rate: 350.0,
    ),
    Currency(
      code: 'CLP',
      name: 'Chilean Peso',
      symbol: '\$',
      flag: '🇨🇱',
      rate: 800.0,
    ),
    Currency(
      code: 'COP',
      name: 'Colombian Peso',
      symbol: '\$',
      flag: '🇨🇴',
      rate: 3800.0,
    ),
    Currency(
      code: 'PEN',
      name: 'Peruvian Sol',
      symbol: 'S/',
      flag: '🇵🇪',
      rate: 3.7,
    ),
    Currency(
      code: 'UYU',
      name: 'Uruguayan Peso',
      symbol: '\$U',
      flag: '🇺🇾',
      rate: 38.0,
    ),
    Currency(
      code: 'PYG',
      name: 'Paraguayan Guarani',
      symbol: '₲',
      flag: '🇵🇾',
      rate: 7200.0,
    ),
    Currency(
      code: 'BOB',
      name: 'Bolivian Boliviano',
      symbol: 'Bs',
      flag: '🇧🇴',
      rate: 6.9,
    ),
    Currency(
      code: 'VES',
      name: 'Venezuelan Bolívar',
      symbol: 'Bs.S',
      flag: '🇻🇪',
      rate: 36.0,
    ),
    Currency(
      code: 'GYD',
      name: 'Guyanese Dollar',
      symbol: 'G\$',
      flag: '🇬🇾',
      rate: 210.0,
    ),
    Currency(
      code: 'SRD',
      name: 'Surinamese Dollar',
      symbol: '\$',
      flag: '🇸🇷',
      rate: 38.0,
    ),
    Currency(
      code: 'TTD',
      name: 'Trinidad and Tobago Dollar',
      symbol: 'TT\$',
      flag: '🇹🇹',
      rate: 6.8,
    ),
    Currency(
      code: 'BBD',
      name: 'Barbadian Dollar',
      symbol: 'Bds\$',
      flag: '🇧🇧',
      rate: 2.0,
    ),
    Currency(
      code: 'JMD',
      name: 'Jamaican Dollar',
      symbol: 'J\$',
      flag: '🇯🇲',
      rate: 155.0,
    ),
    Currency(
      code: 'BZD',
      name: 'Belize Dollar',
      symbol: 'BZ\$',
      flag: '🇧🇿',
      rate: 2.0,
    ),
    Currency(
      code: 'GTQ',
      name: 'Guatemalan Quetzal',
      symbol: 'Q',
      flag: '🇬🇹',
      rate: 7.8,
    ),
    Currency(
      code: 'HNL',
      name: 'Honduran Lempira',
      symbol: 'L',
      flag: '🇭🇳',
      rate: 24.5,
    ),
    Currency(
      code: 'NIO',
      name: 'Nicaraguan Córdoba',
      symbol: 'C\$',
      flag: '🇳🇮',
      rate: 36.0,
    ),
    Currency(
      code: 'CRC',
      name: 'Costa Rican Colón',
      symbol: '₡',
      flag: '🇨🇷',
      rate: 520.0,
    ),
    Currency(
      code: 'PAB',
      name: 'Panamanian Balboa',
      symbol: 'B/.',
      flag: '🇵🇦',
      rate: 1.0,
    ),
    Currency(
      code: 'DOP',
      name: 'Dominican Peso',
      symbol: 'RD\$',
      flag: '🇩🇴',
      rate: 55.0,
    ),
    Currency(
      code: 'HTG',
      name: 'Haitian Gourde',
      symbol: 'G',
      flag: '🇭🇹',
      rate: 130.0,
    ),
    Currency(
      code: 'CUP',
      name: 'Cuban Peso',
      symbol: '\$',
      flag: '🇨🇺',
      rate: 25.0,
    ),
    Currency(
      code: 'ANG',
      name: 'Netherlands Antillean Guilder',
      symbol: 'ƒ',
      flag: '🇨🇼',
      rate: 1.79,
    ),
    Currency(
      code: 'AWG',
      name: 'Aruban Florin',
      symbol: 'ƒ',
      flag: '🇦🇼',
      rate: 1.80,
    ),
    Currency(
      code: 'XCD',
      name: 'East Caribbean Dollar',
      symbol: '\$',
      flag: '🇦🇬',
      rate: 2.70,
    ),

    // Oceania
    Currency(
      code: 'FJD',
      name: 'Fijian Dollar',
      symbol: 'FJ\$',
      flag: '🇫🇯',
      rate: 2.1,
    ),
    Currency(
      code: 'PGK',
      name: 'Papua New Guinean Kina',
      symbol: 'K',
      flag: '🇵🇬',
      rate: 3.5,
    ),
    Currency(
      code: 'SBD',
      name: 'Solomon Islands Dollar',
      symbol: 'SI\$',
      flag: '🇸🇧',
      rate: 8.0,
    ),
    Currency(
      code: 'VUV',
      name: 'Vanuatu Vatu',
      symbol: 'Vt',
      flag: '🇻🇺',
      rate: 110.0,
    ),
    Currency(
      code: 'WST',
      name: 'Samoan Tala',
      symbol: 'WS\$',
      flag: '🇼🇸',
      rate: 2.6,
    ),
    Currency(
      code: 'TOP',
      name: 'Tongan Paʻanga',
      symbol: 'T\$',
      flag: '🇹🇴',
      rate: 2.3,
    ),
    Currency(
      code: 'KID',
      name: 'Kiribati Dollar',
      symbol: '\$',
      flag: '🇰🇮',
      rate: 1.35,
    ),
    Currency(
      code: 'TVD',
      name: 'Tuvaluan Dollar',
      symbol: '\$',
      flag: '🇹🇻',
      rate: 1.35,
    ),

    // Additional Currencies
    Currency(
      code: 'MRU',
      name: 'Mauritanian Ouguiya',
      symbol: 'UM',
      flag: '🇲🇷',
      rate: 36.0,
    ),
    Currency(
      code: 'BOV',
      name: 'Bolivian Mvdol',
      symbol: 'BOV',
      flag: '🇧🇴',
      rate: 6.9,
    ),
    Currency(
      code: 'CHE',
      name: 'WIR Euro',
      symbol: 'CHE',
      flag: '🇨🇭',
      rate: 0.92,
    ),
    Currency(
      code: 'CHW',
      name: 'WIR Franc',
      symbol: 'CHW',
      flag: '🇨🇭',
      rate: 0.92,
    ),
    Currency(
      code: 'COU',
      name: 'Colombian Unidad de Valor Real',
      symbol: 'COU',
      flag: '🇨🇴',
      rate: 3800.0,
    ),
    Currency(
      code: 'MXV',
      name: 'Mexican Unidad de Inversion',
      symbol: 'MXV',
      flag: '🇲🇽',
      rate: 20.0,
    ),
    Currency(
      code: 'SVC',
      name: 'Salvadoran Colón',
      symbol: '\$',
      flag: '🇸🇻',
      rate: 8.75,
    ),
    Currency(
      code: 'CLF',
      name: 'Chilean Unidad de Fomento',
      symbol: 'CLF',
      flag: '🇨🇱',
      rate: 0.03,
    ),
    Currency(
      code: 'KYD',
      name: 'Cayman Islands Dollar',
      symbol: 'CI\$',
      flag: '🇰🇾',
      rate: 0.83,
    ),
    Currency(
      code: 'FKP',
      name: 'Falkland Islands Pound',
      symbol: '£',
      flag: '🇫🇰',
      rate: 0.73,
    ),
    Currency(
      code: 'SHP',
      name: 'Saint Helena Pound',
      symbol: '£',
      flag: '🇸🇭',
      rate: 0.73,
    ),
    Currency(
      code: 'GGP',
      name: 'Guernsey Pound',
      symbol: '£',
      flag: '🇬🇬',
      rate: 0.73,
    ),
    Currency(
      code: 'IMP',
      name: 'Manx Pound',
      symbol: '£',
      flag: '🇮🇲',
      rate: 0.73,
    ),
    Currency(
      code: 'JEP',
      name: 'Jersey Pound',
      symbol: '£',
      flag: '🇯🇪',
      rate: 0.73,
    ),
    Currency(
      code: 'BMD',
      name: 'Bermudian Dollar',
      symbol: '\$',
      flag: '🇧🇲',
      rate: 1.0,
    ),
    Currency(
      code: 'BSD',
      name: 'Bahamian Dollar',
      symbol: 'B\$',
      flag: '🇧🇸',
      rate: 1.0,
    ),
    Currency(
      code: 'CKD',
      name: 'Cook Islands Dollar',
      symbol: '\$',
      flag: '🇨🇰',
      rate: 1.45,
    ),
    Currency(
      code: 'SLL',
      name: 'Sierra Leonean Leone',
      symbol: 'Le',
      flag: '🇸🇱',
      rate: 18000.0,
    ),
    Currency(
      code: 'TND',
      name: 'Tunisian Dinar',
      symbol: 'د.ت',
      flag: '🇹🇳',
      rate: 2.8,
    ),
  ];

  static List<Currency> getPopularCurrencies() => List.from(_popularCurrencies);

  static Currency? getCurrencyByCode(String code) {
    return _popularCurrencies.firstWhere(
      (currency) => currency.code == code,
      orElse:
          () => Currency(
            code: code,
            name: code,
            symbol: code,
            flag: '🏳️',
            rate: 1.0,
          ),
    );
  }

  static Future<Map<String, double>> fetchExchangeRates({
    String baseCurrency = 'USD',
  }) async {
    // Check if we have cached rates that are still valid
    if (_lastUpdate != null &&
        DateTime.now().difference(_lastUpdate!) < _cacheDuration &&
        _cachedRates.isNotEmpty) {
      return _cachedRates.map((key, currency) => MapEntry(key, currency.rate));
    }

    try {
      // Try primary API
      final response = await http
          .get(
            Uri.parse('$_baseUrl/$baseCurrency'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;

        // Update cache
        _cachedRates.clear();
        rates.forEach((code, rate) {
          final currency = getCurrencyByCode(code);
          if (currency != null) {
            _cachedRates[code] = currency.copyWith(
              rate: (rate as num).toDouble(),
            );
          }
        });
        _lastUpdate = DateTime.now();

        return rates.map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        );
      }
    } catch (e) {
      print('Primary API failed: $e');
    }

    try {
      // Try fallback API
      final response = await http
          .get(
            Uri.parse('$_fallbackUrl?base=$baseCurrency'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;

        // Update cache
        _cachedRates.clear();
        rates.forEach((code, rate) {
          final currency = getCurrencyByCode(code);
          if (currency != null) {
            _cachedRates[code] = currency.copyWith(
              rate: (rate as num).toDouble(),
            );
          }
        });
        _lastUpdate = DateTime.now();

        return rates.map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        );
      }
    } catch (e) {
      print('Fallback API failed: $e');
    }

    // Return cached rates or default rates if API fails
    if (_cachedRates.isNotEmpty) {
      return _cachedRates.map((key, currency) => MapEntry(key, currency.rate));
    }

    // Return default rates as last resort
    final defaultRates = <String, double>{};
    for (final currency in _popularCurrencies) {
      defaultRates[currency.code] = currency.rate;
    }
    return defaultRates;
  }

  static double convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
    required Map<String, double> rates,
  }) {
    if (fromCurrency == toCurrency) return amount;

    // Convert to USD first, then to target currency
    double usdAmount = amount;
    if (fromCurrency != 'USD') {
      usdAmount = amount / (rates[fromCurrency] ?? 1.0);
    }

    if (toCurrency == 'USD') return usdAmount;

    return usdAmount * (rates[toCurrency] ?? 1.0);
  }

  static Future<double> convert({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) async {
    final rates = await fetchExchangeRates();
    return convertCurrency(
      amount: amount,
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      rates: rates,
    );
  }
}
