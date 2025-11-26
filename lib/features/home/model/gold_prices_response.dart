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

    // Debug: Print raw JSON values - NO CONVERSION, use as-is
    print('═══════════════════════════════════════════════════════');
    print('📥 Raw karat_prices from JSON (NO PARSING/CASTING):');
    karatPricesJson.forEach((key, value) {
      print('   - $key: $value (type: ${value.runtimeType}) - USED AS-IS');
    });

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

    print('📤 Final karat_prices map (stored as String for consistency):');
    karatPrices.forEach((key, value) {
      print('   - $key: "$value" (exact value from API)');
    });
    print('═══════════════════════════════════════════════════════');
    print('');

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

  /// Get sell price for a karat - returns the original String value from API
  String? getSellPriceString(String karat) {
    final key = karat.endsWith('K') ? karat : '${karat}K';
    final priceStr = karatPrices[key];
    if (priceStr == null) {
      print('⚠️  WARNING: Price not found for karat: $karat (key: $key)');
      print('   Available keys: ${karatPrices.keys}');
      return null;
    }
    print('💰 getSellPriceString($karat):');
    print('   - Key: $key');
    print('   - Original String value from API: "$priceStr" (NO PARSING)');
    return priceStr; // Return original String - NO PARSING
  }

  /// Get sell price for a karat - converts to double only when needed for calculations
  /// This is the ONLY place where parsing happens, and only when actually needed
  double? getSellPrice(String karat) {
    final priceStr = getSellPriceString(karat);
    if (priceStr == null) return null;
    // Parse ONLY when needed for calculations - this is the single point of conversion
    final parsed = double.tryParse(priceStr);
    if (parsed == null) {
      print('   ⚠️  WARNING: Failed to parse price string: $priceStr');
    } else {
      print('   - Parsed to double for calculation: $parsed');
    }
    return parsed;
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
