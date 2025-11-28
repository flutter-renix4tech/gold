import 'package:aspire_tech/features/home/model/province.dart';

/// Model for Provinces API Response
class ProvincesResponse {
  final bool status;
  final String message;
  final List<Province> data;

  const ProvincesResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProvincesResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'] as List<dynamic>? ?? [];
    final provinces = dataJson
        .map((provinceJson) => Province.fromJson(provinceJson as Map<String, dynamic>))
        .toList();

    return ProvincesResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: provinces,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.map((province) => province.toJson()).toList(),
    };
  }
}

