import 'package:equatable/equatable.dart';

class DiscoverProductModel extends Equatable {
  final String productId;
  final String name;
  final String description;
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
    this.description = '',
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
      productId: json['productId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      brandName: json['brandName']?.toString() ?? '',
      brandId: json['brandId']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      subCategoryName: json['subCategoryName']?.toString() ?? '',
      rating: json['rating']?.toString() ?? '0',
      mrp: json['mrp']?.toString() ?? '0',
      sellingPrice: json['sellingPrice']?.toString() ?? '0',
      priceType: json['priceType']?.toString() ?? '',
      bulkPricing: (json['bulkPricing'] as List<dynamic>? ?? [])
          .map((e) => BulkPricingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      isExpressDelivery:
          json['isExpressDelivery'] ?? json['expressDelivery'] ?? false,
      isBestSeller: json['isBestSeller'] ?? json['bestSeller'] ?? false,
      itemCount: _toInt(json['itemCount']),
      stockQuantity: _toInt(json['stockQuantity']),
    );
  }

  DiscoverProductModel copyWith({
    String? productId,
    String? name,
    String? description,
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
      description: description ?? this.description,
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
    description,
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

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

class BulkPricingModel extends Equatable {
  final int minQty;
  final double price;

  const BulkPricingModel({required this.minQty, required this.price});

  factory BulkPricingModel.fromJson(Map<String, dynamic> json) {
    return BulkPricingModel(
      minQty: _toInt(json['minQty']),
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
    );
  }

  @override
  List<Object?> get props => [minQty, price];
}