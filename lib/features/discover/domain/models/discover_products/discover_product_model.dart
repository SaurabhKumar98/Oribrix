import 'package:equatable/equatable.dart';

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
  final int itemCount;
  final int stockQuantity;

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
    required this.itemCount,
    required this.stockQuantity,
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
      itemCount: json['itemCount'] ?? 0,
      stockQuantity: json['stockQuantity'] ?? 0,
    );
  }

  DiscoverProductModel copyWith({
    String? productId,
    String? name,
    String? thumbnail,
    String? brandName,
    String? brandId,
    String? categoryName,
    String? subCategoryName,
    String? rating,
    String? mrp,
    String? sellingPrice,
    String? priceType,
    List<BulkPricingModel>? bulkPricing,
    bool? isExpressDelivery,
    bool? isBestSeller,
    int? itemCount,
    int? stockQuantity,
  }) {
    return DiscoverProductModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      thumbnail: thumbnail ?? this.thumbnail,
      brandName: brandName ?? this.brandName,
      brandId: brandId ?? this.brandId,
      categoryName: categoryName ?? this.categoryName,
      subCategoryName: subCategoryName ?? this.subCategoryName,
      rating: rating ?? this.rating,
      mrp: mrp ?? this.mrp,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      priceType: priceType ?? this.priceType,
      bulkPricing: bulkPricing ?? this.bulkPricing,
      isExpressDelivery: isExpressDelivery ?? this.isExpressDelivery,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      itemCount: itemCount ?? this.itemCount,
      stockQuantity: stockQuantity ?? this.stockQuantity,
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
    itemCount,
    stockQuantity,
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
