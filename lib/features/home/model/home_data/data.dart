import 'service.dart';

class Data {
  List<Service>? services;

  String? whatsAppSupportNumber;

  Data({
    this.services,
    this.whatsAppSupportNumber,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        services: (json['services'] as List<dynamic>?)
            ?.map((e) => Service.fromJson(e as Map<String, dynamic>))
            .toList(),
        whatsAppSupportNumber: json['support_number'],
      );
}
