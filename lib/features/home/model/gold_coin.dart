/// Model for Gold Coin data
class GoldCoin {
  final String weight;
  final int goldEra;
  final int sam;
  final int btc;

  const GoldCoin({
    required this.weight,
    required this.goldEra,
    required this.sam,
    required this.btc,
  });

  /// Create from Map
  factory GoldCoin.fromMap(Map<String, dynamic> map) {
    return GoldCoin(
      weight: map['weight'] as String,
      goldEra: map['goldEra'] as int,
      sam: map['sam'] as int,
      btc: map['btc'] as int,
    );
  }

  /// Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'weight': weight,
      'goldEra': goldEra,
      'sam': sam,
      'btc': btc,
    };
  }
}







