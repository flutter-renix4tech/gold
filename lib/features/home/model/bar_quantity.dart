/// Model for bar quantity tracking
class BarQuantity {
  final String weight;
  int quantity;

  BarQuantity({
    required this.weight,
    this.quantity = 0,
  });

  /// Update quantity with delta
  void updateQuantity(int delta) {
    quantity = (quantity + delta).clamp(0, 99999);
  }

  /// Reset quantity to zero
  void reset() {
    quantity = 0;
  }
}







