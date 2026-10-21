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

  // New
  final String? color;
  final String? colorName;
  final String? backgroundColor;
  final String? textColor;
  final String? categoryName;
  final String? redirectType;
  final String? referenceId;
  final BroadCastScreenHint? screenHint;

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
    this.color,
    this.colorName,
    this.backgroundColor,
    this.textColor,
    this.categoryName,
    this.redirectType,
    this.referenceId,
    this.screenHint,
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
      color: json['color']?.toString(),
      colorName: json['colorName']?.toString(),
      backgroundColor: json['backgroundColor']?.toString(),
      textColor: json['textColor']?.toString(),
      categoryName: json['categoryName']?.toString(),
      redirectType: json['redirectType']?.toString(),
      referenceId: json['referenceId']?.toString(),
      screenHint: json['screenHint'] is Map<String, dynamic>
          ? BroadCastScreenHint.fromJson(
              json['screenHint'] as Map<String, dynamic>,
            )
          : null,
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
      'color': color,
      'colorName': colorName,
      'backgroundColor': backgroundColor,
      'textColor': textColor,
      'categoryName': categoryName,
      'redirectType': redirectType,
      'referenceId': referenceId,
      'screenHint': screenHint?.toJson(),
    };
  }

  /// Which screen to open: screenHint first, then redirectType.
  String get target =>
      (screenHint?.screen ?? redirectType ?? '').trim().toUpperCase();

  bool get hasAction => target.isNotEmpty || url.trim().isNotEmpty;
}

class BroadCastScreenHint {
  final String screen;
  final String action;
  final String title;
  final String target;
  final String route;
  final Map<String, dynamic> params;

  const BroadCastScreenHint({
    required this.screen,
    required this.action,
    required this.title,
    required this.target,
    required this.route,
    required this.params,
  });

  factory BroadCastScreenHint.fromJson(Map<String, dynamic> json) {
    return BroadCastScreenHint(
      screen: json['screen']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      target: json['target']?.toString() ?? '',
      route: json['route']?.toString() ?? '',
      params: json['params'] is Map
          ? Map<String, dynamic>.from(json['params'] as Map)
          : <String, dynamic>{},
    );
  }

  Map<String, dynamic> toJson() => {
    'screen': screen,
    'action': action,
    'title': title,
    'target': target,
    'route': route,
    'params': params,
  };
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
