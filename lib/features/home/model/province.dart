import 'package:aspire_tech/features/home/model/branch.dart';

/// Model for Province
class Province {
  final int id;
  final String name;
  final String code;
  final String? notes;
  final List<Branch> branches;

  const Province({
    required this.id,
    required this.name,
    required this.code,
    this.notes,
    required this.branches,
  });

  factory Province.fromJson(Map<String, dynamic> json) {
    final branchesJson = json['branches'] as List<dynamic>? ?? [];
    final branches = branchesJson
        .map((branchJson) => Branch.fromJson(branchJson as Map<String, dynamic>))
        .toList();

    return Province(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      notes: json['notes'] as String?,
      branches: branches,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'notes': notes,
      'branches': branches.map((branch) => branch.toJson()).toList(),
    };
  }

  Province copyWith({
    int? id,
    String? name,
    String? code,
    String? notes,
    List<Branch>? branches,
  }) {
    return Province(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      notes: notes ?? this.notes,
      branches: branches ?? this.branches,
    );
  }
}

