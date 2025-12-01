import 'package:aspire_tech/features/home/model/banner.dart';

/// Model for Banners API Response
class BannersResponse {
  final bool status;
  final String message;
  final List<Banner> data;

  const BannersResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory BannersResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'] as List<dynamic>? ?? [];
    final banners = dataJson
        .map((bannerJson) => Banner.fromJson(bannerJson as Map<String, dynamic>))
        .toList();

    // Filter only active banners and sort by sort_order
    final activeBanners = banners
        .where((banner) => banner.active)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return BannersResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: activeBanners,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.map((banner) => banner.toJson()).toList(),
    };
  }
}












