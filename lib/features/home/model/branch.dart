/// Model for Branch
class Branch {
  final int id;
  final String name;
  final String address;
  final String phone;
  final double? lat;
  final double? lng;
  final int active;

  const Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    this.lat,
    this.lng,
    required this.active,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      lat: json['lat'] != null ? (json['lat'] as num?)?.toDouble() : null,
      lng: json['lng'] != null ? (json['lng'] as num?)?.toDouble() : null,
      active: json['active'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'lat': lat,
      'lng': lng,
      'active': active,
    };
  }

  Branch copyWith({
    int? id,
    String? name,
    String? address,
    String? phone,
    double? lat,
    double? lng,
    int? active,
  }) {
    return Branch(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      active: active ?? this.active,
    );
  }
}

