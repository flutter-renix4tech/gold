/// Model for Latest Prices API Response
class LatestPricesResponse {
  final bool status;
  final String message;
  final List<LatestPriceData>? data;

  const LatestPricesResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory LatestPricesResponse.fromJson(Map<String, dynamic> json) {
    return LatestPricesResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null
          ? (json['data'] as List)
              .map((item) => LatestPriceData.fromJson(item as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  /// Get XAU (Gold) data from the list
  LatestPriceData? get goldData {
    if (data == null) return null;
    try {
      return data!.firstWhere((item) => item.metal == 'XAU');
    } catch (e) {
      return null;
    }
  }
}

/// Model for Latest Price Data
class LatestPriceData {
  final int id;
  final int timestamp;
  final String baseCurrency;
  final String metal;
  final String weightUnit;
  final String weightName;
  final String? ask; // Original String from API - NO PARSING
  final String? bid; // Original String from API - NO PARSING
  final String? price; // Original String from API - NO PARSING
  final String? price24k; // Original String from API - NO PARSING

  const LatestPriceData({
    required this.id,
    required this.timestamp,
    required this.baseCurrency,
    required this.metal,
    required this.weightUnit,
    required this.weightName,
    this.ask,
    this.bid,
    this.price,
    this.price24k,
  });

  factory LatestPriceData.fromJson(Map<String, dynamic> json) {
    // NO PARSING - preserve original values as String
    return LatestPriceData(
      id: json['id'] as int? ?? 0,
      timestamp: json['timestamp'] as int? ?? 0,
      baseCurrency: json['base_currency'] as String? ?? 'EGP',
      metal: json['metal'] as String? ?? '',
      weightUnit: json['weight_unit'] as String? ?? '',
      weightName: json['weight_name'] as String? ?? '',
      ask: json['ask']?.toString(), // Preserve as String
      bid: json['bid']?.toString(), // Preserve as String
      price: json['price']?.toString(), // Preserve as String
      price24k: json['price_24k']?.toString(), // Preserve as String
    );
  }

  /// Calculate price gap (ask - bid) - parse ONLY when needed for calculation
  double? getPriceGap() {
    if (ask == null || bid == null) return null;
    // Parse ONLY when needed for calculation
    final askValue = double.tryParse(ask!);
    final bidValue = double.tryParse(bid!);
    if (askValue == null || bidValue == null) return null;
    return askValue - bidValue;
  }
}














