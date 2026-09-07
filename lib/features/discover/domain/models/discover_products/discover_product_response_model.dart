import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

class DiscoverProductResponseModel extends Equatable {
  final bool success;
  final String message;
  final DiscoverProductDataModel data;

  const DiscoverProductResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory DiscoverProductResponseModel.fromJson(Map<String, dynamic> json) {
    return DiscoverProductResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: DiscoverProductDataModel.fromJson(json['data'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class DiscoverProductDataModel extends Equatable {
  final List<DiscoverProductModel> products;
  final List<BrandModel> brands;
  final PaginationModel pagination;

  const DiscoverProductDataModel({
    required this.products,
    required this.brands,
    required this.pagination,
  });

  factory DiscoverProductDataModel.fromJson(Map<String, dynamic> json) {
    return DiscoverProductDataModel(
      products: (json['products'] as List<dynamic>? ?? [])
          .map((e) => DiscoverProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      brands: (json['brands'] as List<dynamic>? ?? [])
          .map((e) => BrandModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      pagination: PaginationModel.fromJson(json['pagination'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [products, brands, pagination];
}

class BrandModel extends Equatable {
  final String brandId;
  final String brandName;

  const BrandModel({required this.brandId, required this.brandName});

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      brandId: json['brandId'] ?? '',
      brandName: json['brandName'] ?? '',
    );
  }

  @override
  List<Object?> get props => [brandId, brandName];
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
      totalPages: json['totalPages'] ?? 1,
    );
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages];
}
