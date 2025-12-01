/// Model for Banner
class Banner {
  final int id;
  final String title;
  final String? description;
  final String image;
  final String link;
  final bool active;
  final int sortOrder;

  const Banner({
    required this.id,
    required this.title,
    this.description,
    required this.image,
    required this.link,
    required this.active,
    required this.sortOrder,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      image: json['image'] as String? ?? '',
      link: json['link'] as String? ?? '',
      active: json['active'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'link': link,
      'active': active,
      'sort_order': sortOrder,
    };
  }
}











