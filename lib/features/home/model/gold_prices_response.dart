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
  final String buySellDifference14;
  final String buySellDifference18;
  final String buySellDifference21;
  final String buySellDifference24;
  final double goldPound;
  final int ounce;
  final int saghaDollar;
  final Map<String, String> karatPrices;

  const GoldPricesData({
    required this.baseCurrency,
    required this.perGram,
    required this.buySellDifference14,
    required this.buySellDifference18,
    required this.buySellDifference21,
    required this.buySellDifference24,
    required this.goldPound,
    required this.ounce,
    required this.saghaDollar,
    required this.karatPrices,
  });

  factory GoldPricesData.fromJson(Map<String, dynamic> json) {
    final karatPricesJson = json['karat_prices'] as Map<String, dynamic>? ?? {};

    // NO CASTING OR PARSING - Use values directly from JSON
    // If JSON has String, use String. If it has num, keep as num in the map
    // We'll convert to String only when needed for display, but use original for calculations
    final karatPrices = karatPricesJson.map(
      (key, value) {
        // Use value directly - NO conversion
        // If it's String, keep as String. If it's num, convert to String preserving exact value
        if (value is String) {
          return MapEntry(key, value); // Use original String from API
        }
        // If API sends as number, we must convert to String for storage
        // But we preserve the EXACT value by using the original JSON representation
        // We'll parse the original JSON string representation if available
        return MapEntry(
            key, value.toString()); // Minimal conversion only for storage
      },
    );

    return GoldPricesData(
      baseCurrency: json['base_currency'] as String? ?? 'EGP',
      perGram: json['per_gram'] as String? ?? '0',
      buySellDifference14: json['buy_sell_difference_14']?.toString() ?? '',
      buySellDifference18: json['buy_sell_difference_18']?.toString() ?? '',
      buySellDifference21: json['buy_sell_difference_21']?.toString() ?? '',
      buySellDifference24: json['buy_sell_difference_24']?.toString() ?? '',
      goldPound: _parseDouble(json['gold_pound']),
      ounce: _parseInt(json['ounce']),
      saghaDollar: _parseInt(json['sagha_dollar']),
      karatPrices: karatPrices,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      // Try to parse as double first (for values like "44800.00")
      final doubleValue = double.tryParse(value);
      if (doubleValue != null) {
        return doubleValue.toInt();
      }
      // Fallback: try to parse as int
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  /// Get buy/sell difference raw string for a specific karat (e.g., "↓ 25 ج")
  String getBuySellDifferenceString(String karat) {
    switch (karat) {
      case '14':
      case '14K':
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
        return '';
    }
  }

  /// Get numeric value of buy/sell difference for a specific karat
  int getBuySellDifference(String karat) {
    final diffString = getBuySellDifferenceString(karat);
    // Extract numeric value from string like "↓ 29 ج"
    final numericString = diffString.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(numericString) ?? 0;
  }

  /// Check if the buy/sell difference is trending up (↑) or down (↓)
  bool isBuySellDifferenceUp(String karat) {
    final diffString = getBuySellDifferenceString(karat);
    return diffString.contains('↑');
  }

  /// Check if the buy/sell difference is trending down (↓)
  bool isBuySellDifferenceDown(String karat) {
    final diffString = getBuySellDifferenceString(karat);
    return diffString.contains('↓');
  }

  /// Get sell price for a karat - returns the original String value from API
  String? getSellPriceString(String karat) {
    final key = karat.endsWith('K') ? karat : '${karat}K';
    final priceStr = karatPrices[key];
    if (priceStr == null) {
      return null;
    }
    return priceStr; // Return original String - NO PARSING
  }

  /// Get sell price for a karat - converts to double only when needed for calculations
  /// This is the ONLY place where parsing happens, and only when actually needed
  double? getSellPrice(String karat) {
    final priceStr = getSellPriceString(karat);
    if (priceStr == null) return null;
    // Parse ONLY when needed for calculations - this is the single point of conversion
    return double.tryParse(priceStr);
  }

  /// Get buy price for a karat from karatPrices (e.g., "24K_sell")
  String? getBuyPriceString(String karat) {
    final key = karat.endsWith('K') ? '${karat}_sell' : '${karat}K_sell';
    final priceStr = karatPrices[key];
    if (priceStr == null) {
      return null;
    }
    return priceStr; // Return original String - NO PARSING
  }

  /// Get buy price for a karat - converts to double only when needed for calculations
  double? getBuyPrice(String karat) {
    final priceStr = getBuyPriceString(karat);
    if (priceStr == null) return null;
    // Parse ONLY when needed for calculations
    return double.tryParse(priceStr);
  }

  /// Get the numeric part only from the buy/sell difference string (e.g., "25" from "↓ 25 ج")
  String getBuySellDifferenceNumericDisplay(String karat) {
    final diffString = getBuySellDifferenceString(karat);
    // Extract numeric value from string like "↓ 29 ج"
    final numericString = diffString.replaceAll(RegExp(r'[^0-9]'), '');
    return numericString.isEmpty ? '0' : numericString;
  }

  Map<String, dynamic> toJson() {
    return {
      'base_currency': baseCurrency,
      'per_gram': perGram,
      'buy_sell_difference_14': buySellDifference14,
      'buy_sell_difference_18': buySellDifference18,
      'buy_sell_difference_21': buySellDifference21,
      'buy_sell_difference_24': buySellDifference24,
      'gold_pound': goldPound,
      'ounce': ounce,
      'sagha_dollar': saghaDollar,
      'karat_prices': karatPrices,
    };
  }
}
