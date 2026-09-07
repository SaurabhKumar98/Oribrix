import 'package:equatable/equatable.dart';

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

class DiscoverProductModel extends Equatable {
  final String productId;
  final String name;
  final String thumbnail;
  final String brandName;
  final String brandId;
  final String categoryName;
  final String subCategoryName;
  final String rating;
  final String mrp;
  final String sellingPrice;
  final String priceType;
  final List<BulkPricingModel> bulkPricing;
  final bool isExpressDelivery;
  final bool isBestSeller;

  const DiscoverProductModel({
    required this.productId,
    required this.name,
    required this.thumbnail,
    required this.brandName,
    required this.brandId,
    required this.categoryName,
    required this.subCategoryName,
    required this.rating,
    required this.mrp,
    required this.sellingPrice,
    required this.priceType,
    required this.bulkPricing,
    required this.isExpressDelivery,
    required this.isBestSeller,
  });

  factory DiscoverProductModel.fromJson(Map<String, dynamic> json) {
    return DiscoverProductModel(
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      brandName: json['brandName'] ?? '',
      brandId: json['brandId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      subCategoryName: json['subCategoryName'] ?? '',
      rating: json['rating']?.toString() ?? '0',
      mrp: json['mrp']?.toString() ?? '0',
      sellingPrice: json['sellingPrice']?.toString() ?? '0',
      priceType: json['priceType'] ?? '',
      bulkPricing: (json['bulkPricing'] as List<dynamic>? ?? [])
          .map((e) => BulkPricingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      isExpressDelivery: json['expressDelivery'] ?? false,
      isBestSeller: json['bestSeller'] ?? false,
    );
  }

  @override
  List<Object?> get props => [
    productId,
    name,
    thumbnail,
    brandName,
    brandId,
    categoryName,
    subCategoryName,
    rating,
    mrp,
    sellingPrice,
    priceType,
    bulkPricing,
    isExpressDelivery,
    isBestSeller,
  ];
}

class BulkPricingModel extends Equatable {
  final int minQty;
  final double price;

  const BulkPricingModel({required this.minQty, required this.price});

  factory BulkPricingModel.fromJson(Map<String, dynamic> json) {
    return BulkPricingModel(
      minQty: json['minQty'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  @override
  List<Object?> get props => [minQty, price];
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
