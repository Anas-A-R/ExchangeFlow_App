class Currency {
  final String code;
  final String name;
  final String symbol;
  final String flag;
  final double rate;

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.flag,
    required this.rate,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      symbol: json['symbol'] ?? '',
      flag: json['flag'] ?? '',
      rate: (json['rate'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'symbol': symbol,
      'flag': flag,
      'rate': rate,
    };
  }

  Currency copyWith({
    String? code,
    String? name,
    String? symbol,
    String? flag,
    double? rate,
  }) {
    return Currency(
      code: code ?? this.code,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      flag: flag ?? this.flag,
      rate: rate ?? this.rate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Currency && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => '$name ($code)';
}

class CurrencyPair {
  final Currency from;
  final Currency to;
  final double amount;
  final double convertedAmount;
  final DateTime timestamp;

  const CurrencyPair({
    required this.from,
    required this.to,
    required this.amount,
    required this.convertedAmount,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'from': from.toJson(),
      'to': to.toJson(),
      'amount': amount,
      'convertedAmount': convertedAmount,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CurrencyPair.fromJson(Map<String, dynamic> json) {
    return CurrencyPair(
      from: Currency.fromJson(json['from']),
      to: Currency.fromJson(json['to']),
      amount: (json['amount'] ?? 0.0).toDouble(),
      convertedAmount: (json['convertedAmount'] ?? 0.0).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
