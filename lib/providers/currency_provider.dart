import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/currency.dart';
import '../services/currency_service.dart';

class CurrencyProvider with ChangeNotifier {
  Currency _fromCurrency = CurrencyService.getCurrencyByCode('USD')!;
  Currency _toCurrency = CurrencyService.getCurrencyByCode('EUR')!;
  double _amount = 1.0;
  double _convertedAmount = 0.0;
  bool _isLoading = false;
  String? _error;
  List<CurrencyPair> _conversionHistory = [];
  List<String> _favoriteCurrencies = ['USD', 'EUR', 'GBP', 'JPY'];
  Map<String, double> _exchangeRates = {};

  // Getters
  Currency get fromCurrency => _fromCurrency;
  Currency get toCurrency => _toCurrency;
  double get amount => _amount;
  double get convertedAmount => _convertedAmount;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<CurrencyPair> get conversionHistory => _conversionHistory;
  List<String> get favoriteCurrencies => _favoriteCurrencies;
  Map<String, double> get exchangeRates => _exchangeRates;

  CurrencyProvider() {
    _loadPreferences();
    _loadExchangeRates();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // Load favorite currencies
    final favorites = prefs.getStringList('favorite_currencies');
    if (favorites != null) {
      _favoriteCurrencies = favorites;
    }

    // Load last used currencies
    final fromCode = prefs.getString('last_from_currency');
    final toCode = prefs.getString('last_to_currency');

    if (fromCode != null) {
      final currency = CurrencyService.getCurrencyByCode(fromCode);
      if (currency != null) _fromCurrency = currency;
    }

    if (toCode != null) {
      final currency = CurrencyService.getCurrencyByCode(toCode);
      if (currency != null) _toCurrency = currency;
    }

    notifyListeners();
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_currencies', _favoriteCurrencies);
    await prefs.setString('last_from_currency', _fromCurrency.code);
    await prefs.setString('last_to_currency', _toCurrency.code);
  }

  Future<void> _loadExchangeRates() async {
    _setLoading(true);
    try {
      _exchangeRates = await CurrencyService.fetchExchangeRates();
      await _performConversion();
      _clearError();
    } catch (e) {
      _setError('Failed to load exchange rates: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _performConversion() async {
    if (_amount <= 0) {
      _convertedAmount = 0.0;
      return;
    }

    try {
      _convertedAmount = CurrencyService.convertCurrency(
        amount: _amount,
        fromCurrency: _fromCurrency.code,
        toCurrency: _toCurrency.code,
        rates: _exchangeRates,
      );
      _clearError();
    } catch (e) {
      _setError('Conversion failed: ${e.toString()}');
    }
  }

  void setAmount(double amount) {
    _amount = amount;
    _performConversion();
    notifyListeners();
  }

  void setFromCurrency(Currency currency) {
    _fromCurrency = currency;
    _performConversion();
    _savePreferences();
    notifyListeners();
  }

  void setToCurrency(Currency currency) {
    _toCurrency = currency;
    _performConversion();
    _savePreferences();
    notifyListeners();
  }

  void swapCurrencies() {
    final temp = _fromCurrency;
    _fromCurrency = _toCurrency;
    _toCurrency = temp;
    _performConversion();
    _savePreferences();
    notifyListeners();
  }

  void addToHistory() {
    if (_amount > 0 && _convertedAmount > 0) {
      final pair = CurrencyPair(
        from: _fromCurrency,
        to: _toCurrency,
        amount: _amount,
        convertedAmount: _convertedAmount,
        timestamp: DateTime.now(),
      );

      _conversionHistory.insert(0, pair);

      // Keep only last 50 conversions
      if (_conversionHistory.length > 50) {
        _conversionHistory = _conversionHistory.take(50).toList();
      }

      notifyListeners();
    }
  }

  void clearHistory() {
    _conversionHistory.clear();
    notifyListeners();
  }

  void toggleFavorite(String currencyCode) {
    if (_favoriteCurrencies.contains(currencyCode)) {
      _favoriteCurrencies.remove(currencyCode);
    } else {
      _favoriteCurrencies.add(currencyCode);
    }
    _savePreferences();
    notifyListeners();
  }

  bool isFavorite(String currencyCode) {
    return _favoriteCurrencies.contains(currencyCode);
  }

  Future<void> refreshRates() async {
    await _loadExchangeRates();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
