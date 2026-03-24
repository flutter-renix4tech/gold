/// Model for Blog
class Blog {
  final int id;
  final String title;
  final String? slug;
  final String? excerpt;
  final String? content;
  final String? category;
  final String? status;
  final bool isFeatured;
  final int views;
  final int readingTime;
  final String? image;
  final BlogSeo? seo;
  final BlogAuthor? author;
  final String? publishedAt;
  final String? createdAt;
  final String? updatedAt;

  const Blog({
    required this.id,
    required this.title,
    this.slug,
    this.excerpt,
    this.content,
    this.category,
    this.status,
    required this.isFeatured,
    required this.views,
    required this.readingTime,
    this.image,
    this.seo,
    this.author,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Blog.fromJson(Map<String, dynamic> json) {
    return Blog(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String?,
      excerpt: json['excerpt'] as String?,
      content: json['content'] as String?,
      category: json['category'] as String?,
      status: json['status'] as String?,
      isFeatured: json['is_featured'] as bool? ?? false,
      views: json['views'] as int? ?? 0,
      readingTime: json['reading_time'] as int? ?? 0,
      image: json['image'] as String?,
      seo: json['seo'] != null
          ? BlogSeo.fromJson(json['seo'] as Map<String, dynamic>)
          : null,
      author: json['author'] != null
          ? BlogAuthor.fromJson(json['author'] as Map<String, dynamic>)
          : null,
      publishedAt: json['published_at'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'excerpt': excerpt,
      'content': content,
      'category': category,
      'status': status,
      'is_featured': isFeatured,
      'views': views,
      'reading_time': readingTime,
      'image': image,
      'seo': seo?.toJson(),
      'author': author?.toJson(),
      'published_at': publishedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

/// Model for Blog SEO
class BlogSeo {
  final String? metaTitle;
  final String? metaDescription;
  final String? keywords;

  const BlogSeo({
    this.metaTitle,
    this.metaDescription,
    this.keywords,
  });

  factory BlogSeo.fromJson(Map<String, dynamic> json) {
    return BlogSeo(
      metaTitle: json['meta_title'] as String?,
      metaDescription: json['meta_description'] as String?,
      keywords: json['keywords'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'meta_title': metaTitle,
      'meta_description': metaDescription,
      'keywords': keywords,
    };
  }
}

/// Model for Blog Author
class BlogAuthor {
  final int? id;
  final String? name;

  const BlogAuthor({
    this.id,
    this.name,
  });

  factory BlogAuthor.fromJson(Map<String, dynamic> json) {
    return BlogAuthor(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

