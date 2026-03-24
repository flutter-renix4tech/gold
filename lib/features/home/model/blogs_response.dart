import 'package:aspire_tech/features/home/model/blog.dart';

/// Model for Blogs API Response
class BlogsResponse {
  final bool status;
  final String message;
  final List<Blog> data;
  final BlogsMeta? meta;

  const BlogsResponse({
    required this.status,
    required this.message,
    required this.data,
    this.meta,
  });

  factory BlogsResponse.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List<dynamic>? ?? [];
    return BlogsResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: dataList
          .map((item) => Blog.fromJson(item as Map<String, dynamic>))
          .toList(),
      meta: json['meta'] != null
          ? BlogsMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.map((blog) => blog.toJson()).toList(),
      'meta': meta?.toJson(),
    };
  }
}

/// Model for Blogs Meta (Pagination)
class BlogsMeta {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  const BlogsMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory BlogsMeta.fromJson(Map<String, dynamic> json) {
    return BlogsMeta(
      currentPage: json['current_page'] as int? ?? 1,
      perPage: json['per_page'] as int? ?? 10,
      total: json['total'] as int? ?? 0,
      lastPage: json['last_page'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'per_page': perPage,
      'total': total,
      'last_page': lastPage,
    };
  }
}

