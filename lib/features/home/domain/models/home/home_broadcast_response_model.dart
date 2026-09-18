class HomeBroadCastResponseModel {
  final bool success;
  final String message;
  final List<BroadCast> data;
  final BannerMetaModel? meta;

  const HomeBroadCastResponseModel({
    required this.success,
    required this.message,
    required this.data,
    this.meta,
  });

  factory HomeBroadCastResponseModel.fromJson(Map<String, dynamic> json) {
    return HomeBroadCastResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => BroadCast.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      meta: json['meta'] != null
          ? BannerMetaModel.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
      'meta': meta?.toJson(),
    };
  }
}

class BroadCast {
  final String id;
  final String title;
  final String body;
  final List<String> images;
  final String url;
  final bool isActive;
  final String createdBy;
  final String createdAt;
  final String updatedAt;
  final int version;

  const BroadCast({
    required this.id,
    required this.title,
    required this.body,
    required this.images,
    required this.url,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  });

  factory BroadCast.fromJson(Map<String, dynamic> json) {
    return BroadCast(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      url: json['url'] ?? '',
      isActive: json['isActive'] ?? false,
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      version: json['__v'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'body': body,
      'images': images,
      'url': url,
      'isActive': isActive,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': version,
    };
  }
}

class BannerMetaModel {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const BannerMetaModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory BannerMetaModel.fromJson(Map<String, dynamic> json) {
    return BannerMetaModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 0,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
    };
  }
}
