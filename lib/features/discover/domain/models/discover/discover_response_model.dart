import 'package:equatable/equatable.dart';

class DiscoverResponseModel extends Equatable {
  final bool success;
  final String message;
  final DiscoverDataModel data;

  const DiscoverResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory DiscoverResponseModel.fromJson(Map<String, dynamic> json) {
    return DiscoverResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: DiscoverDataModel.fromJson(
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
  List<Object?> get props => [success, message, data];
}

class DiscoverDataModel extends Equatable {
  final List<DiscoverCategoryModel> categories;
  final PaginationModel pagination;

  const DiscoverDataModel({
    required this.categories,
    required this.pagination,
  });

  factory DiscoverDataModel.fromJson(Map<String, dynamic> json) {
    return DiscoverDataModel(
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((e) => DiscoverCategoryModel.fromJson(e))
          .toList(),
      pagination: PaginationModel.fromJson(
        json['pagination'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categories': categories.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [categories, pagination];
}

class DiscoverCategoryModel extends Equatable {
  final String id;
  final String name;
  final String image;

  const DiscoverCategoryModel({
    required this.id,
    required this.name,
    required this.image,
  });

  factory DiscoverCategoryModel.fromJson(Map<String, dynamic> json) {
    return DiscoverCategoryModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'image': image,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        image,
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

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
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