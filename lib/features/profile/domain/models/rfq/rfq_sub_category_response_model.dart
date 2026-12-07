import 'package:equatable/equatable.dart';

class RfqSubCategoryResponseModel extends Equatable {
  final bool success;
  final String message;
  final List<RFQSubCategory> data;
  final RFQPaginationModel pagination;

  const RfqSubCategoryResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
  });

  factory RfqSubCategoryResponseModel.fromJson(Map<String, dynamic> json) {
    return RfqSubCategoryResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (item) => RFQSubCategory.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      pagination: RFQPaginationModel.fromJson(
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
  List<Object?> get props => [success, message, data, pagination];
}

class RFQSubCategory extends Equatable {
  final String id;
  final String name;
  final String unit;
  final String thumbnail;
  final double mrp;
  final double sellingPrice;
  final double basePrice;
  final double realPrice;
  final String subCategory;
  final String brand;
  final String description;
  final int availableQuantity;

  const RFQSubCategory({
    required this.id,
    required this.name,
    required this.unit,
    required this.thumbnail,
    required this.mrp,
    required this.sellingPrice,
    this.basePrice = 0,
    this.realPrice = 0,
    required this.subCategory,
    required this.brand,
    required this.description,
    this.availableQuantity = 0,
  });

  factory RFQSubCategory.fromJson(Map<String, dynamic> json) {
    return RFQSubCategory(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      unit: json['unit'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0.0,
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0.0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      realPrice: (json['realPrice'] as num?)?.toDouble() ?? 0.0,
      subCategory: json['subCategory'] ?? '',
      brand: json['brand'] ?? '',
      description: json['description'] ?? '',
      availableQuantity: _asInt(
        json['availableQuantity'] ??
            json['availableStock'] ??
            json['stockQuantity'],
      ),
    );
  }

  String get availabilityLabel {
    if (availableQuantity <= 0) return 'Out of stock';
    final label = unit.trim();
    return label.isEmpty
        ? 'Available: $availableQuantity'
        : 'Available: $availableQuantity $label';
  }

  double get displayPrice {
    if (realPrice > 0) return realPrice;
    if (sellingPrice > 0) return sellingPrice;
    return basePrice;
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'unit': unit,
      'thumbnail': thumbnail,
      'mrp': mrp,
      'sellingPrice': sellingPrice,
      'basePrice': basePrice,
      'realPrice': realPrice,
      'subCategory': subCategory,
      'brand': brand,
      'description': description,
      'availableQuantity': availableQuantity,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    unit,
    thumbnail,
    mrp,
    sellingPrice,
    basePrice,
    realPrice,
    subCategory,
    brand,
    description,
    availableQuantity,
  ];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

class RFQPaginationModel extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const RFQPaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory RFQPaginationModel.fromJson(Map<String, dynamic> json) {
    return RFQPaginationModel(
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
  List<Object?> get props => [page, limit, total, totalPages];
}
