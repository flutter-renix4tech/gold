class Service {
  int? id;
  String? name;
  String? image;
  int? hasCategories;

  Service({
    this.id,
    this.name,
    this.image,
    this.hasCategories,
  });

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json['id'] as int?,
        name: json['name'] as String?,
        image: json['image'] as String?,
        hasCategories: json['departments'] as int?,
      );
}
