/// Model for Gold Prices API Response
class GoldPricesResponse {
  final bool status;
  final String message;
  final GoldPricesData? data;

  const GoldPricesResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory GoldPricesResponse.fromJson(Map<String, dynamic> json) {
    return GoldPricesResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null
          ? GoldPricesData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

/// Model for Gold Prices Data
class GoldPricesData {
  final String baseCurrency;
  final String perGram;
  final int buySellDifference14;
  final int buySellDifference18;
  final int buySellDifference21;
  final int buySellDifference24;
  final Map<String, String> karatPrices;

  const GoldPricesData({
    required this.baseCurrency,
    required this.perGram,
    required this.buySellDifference14,
    required this.buySellDifference18,
    required this.buySellDifference21,
    required this.buySellDifference24,
    required this.karatPrices,
  });

  factory GoldPricesData.fromJson(Map<String, dynamic> json) {
    final karatPricesJson = json['karat_prices'] as Map<String, dynamic>? ?? {};
    final karatPrices = karatPricesJson.map(
      (key, value) => MapEntry(key, value.toString()),
    );

    return GoldPricesData(
      baseCurrency: json['base_currency'] as String? ?? 'EGP',
      perGram: json['per_gram'] as String? ?? '0',
      buySellDifference14: _parseInt(json['buy_sell_difference_14']),
      buySellDifference18: _parseInt(json['buy_sell_difference_18']),
      buySellDifference21: _parseInt(json['buy_sell_difference_21']),
      buySellDifference24: _parseInt(json['buy_sell_difference_24']),
      karatPrices: karatPrices,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Get buy/sell difference for a specific karat
  int getBuySellDifference(String karat) {
    switch (karat) {
      case '14':
      case '14K':
        // Use buy_sell_difference_14, if not available (0) use 0
        return buySellDifference14;
      case '18':
      case '18K':
        return buySellDifference18;
      case '21':
      case '21K':
        return buySellDifference21;
      case '24':
      case '24K':
        return buySellDifference24;
      default:
        // Default to 0 for unknown karats
        return 0;
    }
  }

  /// Get sell price for a karat
  double? getSellPrice(String karat) {
    final key = karat.endsWith('K') ? karat : '${karat}K';
    final priceStr = karatPrices[key];
    if (priceStr == null) return null;
    return double.tryParse(priceStr);
  }

  /// Get buy price for a karat (sell price - difference)
  double? getBuyPrice(String karat) {
    final sellPrice = getSellPrice(karat);
    if (sellPrice == null) return null;
    final difference = getBuySellDifference(karat);
    return sellPrice - difference;
  }

  Map<String, dynamic> toJson() {
    return {
      'base_currency': baseCurrency,
      'per_gram': perGram,
      'buy_sell_difference_14': buySellDifference14,
      'buy_sell_difference_18': buySellDifference18,
      'buy_sell_difference_21': buySellDifference21,
      'buy_sell_difference_24': buySellDifference24,
      'karat_prices': karatPrices,
    };
  }
}
