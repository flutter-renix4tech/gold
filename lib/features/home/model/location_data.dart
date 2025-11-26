/// Model for location selection data
class LocationData {
  final String governorate;
  final String branch;
  final String mainBranch;

  const LocationData({
    required this.governorate,
    required this.branch,
    required this.mainBranch,
  });

  /// Create default location
  factory LocationData.defaultLocation() {
    return const LocationData(
      governorate: "المحافظه",
      branch: "الفرع",
      mainBranch: "الفرع الرئيسي - الرياض",
    );
  }

  /// Copy with method for immutability
  LocationData copyWith({
    String? governorate,
    String? branch,
    String? mainBranch,
  }) {
    return LocationData(
      governorate: governorate ?? this.governorate,
      branch: branch ?? this.branch,
      mainBranch: mainBranch ?? this.mainBranch,
    );
  }
}



