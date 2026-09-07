import 'package:equatable/equatable.dart';

class RFQCategoryResponseModel extends Equatable {
  final bool success;
  final String message;
  final List<RfqCategory> data;
  final RfqPagination pagination;

  const RFQCategoryResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
  });

  factory RFQCategoryResponseModel.fromJson(Map<String, dynamic> json) {
    return RFQCategoryResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map(
                (item) => RfqCategory.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      pagination: RfqPagination.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [
        success,
        message,
        data,
        pagination,
      ];
}

class RfqCategory extends Equatable {
  final String id;
  final String name;
  final String image;

  const RfqCategory({
    required this.id,
    required this.name,
    required this.image,
  });

  factory RfqCategory.fromJson(Map<String, dynamic> json) {
    return RfqCategory(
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

class RfqPagination extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const RfqPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory RfqPagination.fromJson(Map<String, dynamic> json) {
    return RfqPagination(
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