class CurrencyRate {
  final String baseCurrency;
  final Map<String, double> rates;
  CurrencyRate({required this.baseCurrency, required this.rates});
  factory CurrencyRate.fromJson(Map<String, dynamic> json) {
    final ratesMap = json['rates'] as Map<String, dynamic>;
    return CurrencyRate(
      baseCurrency: json['base_code'],
      rates: ratesMap.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
    );
  }
}
