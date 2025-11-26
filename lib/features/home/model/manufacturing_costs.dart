class ManufacturingCosts {
  static final Map<String, Map<String, int>> goldBarsManufacturing = {
    "1g": {
      "BTC": 185,
      "SAM": 70,
      "Gold Era": 161,
      "MB": 170,
    },
    "2.5g": {
      "BTC": 110,
      "SAM": 67,
      "Gold Era": 96,
      "MB": 109,
    },
    "5g": {
      "BTC": 85,
      "SAM": 60,
      "Gold Era": 66,
      "MB": 70,
    },
    "10g": {
      "BTC": 82,
      "SAM": 60,
      "Gold Era": 65,
      "MB": 68,
    },
    "20g": {
      "BTC": 80,
      "SAM": 56,
      "Gold Era": 64,
      "MB": 65,
    },
    "31.1g": {
      "BTC": 79,
      "SAM": 56,
      "Gold Era": 63,
      "MB": 64,
    },
    "50g": {
      "BTC": 77,
      "SAM": 56,
      "Gold Era": 61,
      "MB": 62,
    },
    "100g": {
      "BTC": 75,
      "SAM": 55,
      "Gold Era": 60,
      "MB": 60,
    },
    "250g": {
      "BTC": 35,
      "SAM": 31,
      "Gold Era": 34,
      "MB": 34,
    },
  };

  // Manufacturing costs for gold coins (per gram) - from the table image
  // Category 1 (SAM): 70, 65, 47
  // Category 2: 63, 60, 55 (not used in current table)
  // Category 3 (Gold Era): 54, 51, 49
  // Category 4 (BTC): 85, 80, 75
  static final Map<String, Map<String, int>> goldCoinsManufacturing = {
    "ربع جنيه": {
      "BTC": 85, // Category 4
      "SAM": 54, // Category 1
      "Gold Era": 63, // Category 3
    },
    "نصف جنيه": {
      "BTC": 80, // Category 4
      "SAM": 51, // Category 1
      "Gold Era": 60, // Category 3
    },
    "جنيه ذهب": {
      "BTC": 75, // Category 4
      "SAM": 49, // Category 1
      "Gold Era": 55, // Category 3
    },
    "5 جنيه": {
      "BTC": 75, // Using same as جنيه ذهب
      "SAM": 47,
      "Gold Era": 49,
    },
    "10 جنيه": {
      "BTC": 75, // Using same as جنيه ذهب
      "SAM": 47,
      "Gold Era": 49,
    },
  };

  /// Get manufacturing cost for a gold bar
  static int? getBarManufacturingCost(String weight, String company) {
    final cost = goldBarsManufacturing[weight]?[company];
    print('🔍 ManufacturingCosts.getBarManufacturingCost:');
    print('   - Weight: $weight');
    print('   - Company: $company');
    print('   - Cost: $cost');
    if (cost == null) {
      print(
          '   ⚠️  WARNING: Cost is null! Available weights: ${goldBarsManufacturing.keys}');
      print(
          '   ⚠️  Available companies for $weight: ${goldBarsManufacturing[weight]?.keys}');
    }
    return cost;
  }

  /// Get manufacturing cost for a gold coin
  static int? getCoinManufacturingCost(String coinType, String company) {
    return goldCoinsManufacturing[coinType]?[company];
  }

  /// Calculate total weight in grams from weight string
  static double parseWeight(String weight) {
    if (weight.endsWith('g')) {
      final value = weight.replaceAll('g', '');
      final parsed = double.tryParse(value) ?? 0.0;
      print('🔍 ManufacturingCosts.parseWeight:');
      print('   - Input: $weight');
      print('   - Parsed value: $parsed');
      if (parsed == 0.0) {
        print('   ⚠️  WARNING: Failed to parse weight!');
      }
      return parsed;
    }
    print('⚠️  WARNING: Weight does not end with "g": $weight');
    return 0.0;
  }

  /// Calculate coin weight in grams
  static double parseCoinWeight(String coinType) {
    switch (coinType) {
      case "ربع جنيه":
        return 1.75; // Approximate weight for quarter pound gold coin
      case "نصف جنيه":
        return 3.5; // Approximate weight for half pound gold coin
      case "جنيه ذهب":
        return 7.0; // Approximate weight for one pound gold coin
      case "5 جنيه":
        return 35.0;
      case "10 جنيه":
        return 70.0;
      default:
        return 0.0;
    }
  }
}
