import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:aspire_tech/features/home/model/province.dart';

/// Model for location selection data
class LocationData {
  final Province? province;
  final Branch? branch;
  final Branch? mainBranch;

  const LocationData({
    this.province,
    this.branch,
    this.mainBranch,
  });

  /// Create default location
  factory LocationData.defaultLocation() {
    return const LocationData(
      province: null,
      branch: null,
      mainBranch: null,
    );
  }

  /// Copy with method for immutability
  LocationData copyWith({
    Province? province,
    Branch? branch,
    Branch? mainBranch,
  }) {
    return LocationData(
      province: province ?? this.province,
      branch: branch ?? this.branch,
      mainBranch: mainBranch ?? this.mainBranch,
    );
  }

  /// Get governorate name as string (for backward compatibility)
  String get governorateName => province?.name ?? "المحافظه";

  /// Get branch name as string (for backward compatibility)
  String get branchName => branch?.name ?? "الفرع";

  /// Get main branch name as string (for backward compatibility)
  String get mainBranchName => mainBranch?.name ?? "الفرع الرئيسي";
}





