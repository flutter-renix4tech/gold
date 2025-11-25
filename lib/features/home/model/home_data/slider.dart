class Slider {
  int? id;
  String? icon;

  Slider({this.id, this.icon});

  factory Slider.fromJson(Map<String, dynamic> json) => Slider(
        id: json['id'] as int?,
        icon: json['icon'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'icon': icon,
      };
}
