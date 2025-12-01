/// Model for Gold Karat prices
class GoldKarat {
  final String karat;
  final int buyPrice;
  final int sellPrice;

  const GoldKarat({
    required this.karat,
    required this.buyPrice,
    required this.sellPrice,
  });

  /// Create from Map
  factory GoldKarat.fromMap(String karat, Map<String, int> prices) {
    return GoldKarat(
      karat: karat,
      buyPrice: prices['buy'] ?? 0,
      sellPrice: prices['sell'] ?? 0,
    );
  }

  /// Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'buy': buyPrice,
      'sell': sellPrice,
    };
  }
}
















