/// Model for Gold Bar data
class GoldBar {
  final String weight;
  final int goldEra;
  final int sam;
  final int btc;

  const GoldBar({
    required this.weight,
    required this.goldEra,
    required this.sam,
    required this.btc,
  });

  /// Create from Map
  factory GoldBar.fromMap(Map<String, dynamic> map) {
    return GoldBar(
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
















