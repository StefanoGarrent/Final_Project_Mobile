class ExchangeRate {
  final double usd;
  final double idr;
  final double eur;
  final double jpy;

  ExchangeRate({
    required this.usd,
    required this.idr,
    required this.eur,
    required this.jpy,
  });

  factory ExchangeRate.fromJson(Map<String, dynamic> json) {
    
    final rates = json['conversion_rates'];
    return ExchangeRate(
      usd: (rates['USD'] as num).toDouble(),
      idr: (rates['IDR'] as num).toDouble(),
      eur: (rates['EUR'] as num).toDouble(),
      jpy: (rates['JPY'] as num).toDouble(),
    );
  }
}