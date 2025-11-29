/// Model for karat quantity tracking
class BarQuantity {
  final String karat;
  int quantity;

  BarQuantity({
    required this.karat,
    this.quantity = 0,
  });

  /// Update quantity with delta
  void updateQuantity(int delta) {
    quantity = (quantity + delta).clamp(0, 99999);
  }

  /// Set quantity directly
  void setQuantity(int newQuantity) {
    quantity = newQuantity.clamp(0, 99999);
  }

  /// Reset quantity to zero
  void reset() {
    quantity = 0;
  }
}







