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
    final newQuantity = quantity + delta;
    quantity = newQuantity >= 0 ? newQuantity : 0;
  }

  /// Set quantity directly (unlimited)
  void setQuantity(int newQuantity) {
    quantity = newQuantity >= 0 ? newQuantity : 0;
  }

  /// Reset quantity to zero
  void reset() {
    quantity = 0;
  }
}







