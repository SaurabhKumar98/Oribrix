import 'package:equatable/equatable.dart';

class DiscoverSubCategoryResponseModel extends Equatable {
  final bool success;
  final String message;
  final DiscoverSubCategoryDataModel data;

  const DiscoverSubCategoryResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory DiscoverSubCategoryResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiscoverSubCategoryResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: DiscoverSubCategoryDataModel.fromJson(
        json['data'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
    };
  }

  @override
  List<Object?> get props => [
        success,
        message,
        data,
      ];
}

class DiscoverSubCategoryDataModel extends Equatable {
  final List<DiscoverSubCategoryModel> subCategories;
  final PaginationModel pagination;

  const DiscoverSubCategoryDataModel({
    required this.subCategories,
    required this.pagination,
  });

  factory DiscoverSubCategoryDataModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiscoverSubCategoryDataModel(
      subCategories:
          (json['subCategories'] as List<dynamic>? ?? [])
              .map(
                (e) => DiscoverSubCategoryModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
      pagination: PaginationModel.fromJson(
        json['pagination'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subCategories': subCategories.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [
        subCategories,
        pagination,
      ];
}

class DiscoverSubCategoryModel extends Equatable {
  final String id;
  final String categoryId;
  final String name;
  final String slug;
  final int displayOrder;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DiscoverSubCategoryModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.slug,
    required this.displayOrder,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory DiscoverSubCategoryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiscoverSubCategoryModel(
      id: json['_id'] ?? '',
      categoryId: json['categoryId'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      displayOrder: json['displayOrder'] ?? 0,
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'categoryId': categoryId,
      'name': name,
      'slug': slug,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        categoryId,
        name,
        slug,
        displayOrder,
        isActive,
        createdAt,
        updatedAt,
      ];
}

class PaginationModel extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const PaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PaginationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PaginationModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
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

  @override
  List<Object?> get props => [
        page,
        limit,
        total,
        totalPages,
      ];
}