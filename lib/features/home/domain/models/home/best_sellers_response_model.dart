class BestSellersResponseModel {
  final bool success;
  final String message;
  final List<BestSellerProduct> data;
  final BestSellersMetaModel meta;

  const BestSellersResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.meta,
  });

  factory BestSellersResponseModel.fromJson(Map<String, dynamic> json) {
    return BestSellersResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (e) => BestSellerProduct.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      meta: BestSellersMetaModel.fromJson(
        json['meta'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
      'meta': meta.toJson(),
    };
  }
}

class BestSellerProduct {
  final String productId;
  final String name;
  final String thumbnail;
  final String brandName;
  final String categoryName;
  final String subCategoryName;
  final String rating;
  final String type;
  final List<BestSellerBulkPricingModel> bulkPricing;
  final String mrp;
  final String priceType;
  final String sellingPrice;
  final int gstPercentage;
  final int itemCount;
  final int stockQuantity;

  const BestSellerProduct({
    required this.productId,
    required this.name,
    required this.thumbnail,
    required this.brandName,
    required this.categoryName,
    required this.subCategoryName,
    required this.rating,
    required this.type,
    required this.bulkPricing,
    required this.mrp,
    required this.priceType,
    required this.sellingPrice,
    required this.gstPercentage,
    required this.itemCount,
    required this.stockQuantity,
  });

  factory BestSellerProduct.fromJson(Map<String, dynamic> json) {
    return BestSellerProduct(
      productId: json['productId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      brandName: json['brandName']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      subCategoryName: json['subCategoryName']?.toString() ?? '',
      rating: json['rating']?.toString() ?? '0',
      type: json['type']?.toString() ?? '',
      bulkPricing:
          (json['bulkPricing'] as List<dynamic>?)
              ?.map(
                (e) => BestSellerBulkPricingModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      mrp: json['mrp']?.toString() ?? '0',
      priceType: json['priceType']?.toString() ?? '',
      sellingPrice: json['sellingPrice']?.toString() ?? '0',
      gstPercentage: (json['gstPercentage'] as num?)?.toInt() ?? 0,
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
    );
  }

  BestSellerProduct copyWith({
    String? productId,
    String? name,
    String? thumbnail,
    String? brandName,
    String? categoryName,
    String? subCategoryName,
    String? rating,
    String? type,
    List<BestSellerBulkPricingModel>? bulkPricing,
    String? mrp,
    String? priceType,
    String? sellingPrice,
    int? gstPercentage,
    int? itemCount,
    int? stockQuantity,
  }) {
    return BestSellerProduct(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      thumbnail: thumbnail ?? this.thumbnail,
      brandName: brandName ?? this.brandName,
      categoryName: categoryName ?? this.categoryName,
      subCategoryName: subCategoryName ?? this.subCategoryName,
      rating: rating ?? this.rating,
      type: type ?? this.type,
      bulkPricing: bulkPricing ?? this.bulkPricing,
      mrp: mrp ?? this.mrp,
      priceType: priceType ?? this.priceType,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      gstPercentage: gstPercentage ?? this.gstPercentage,
      itemCount: itemCount ?? this.itemCount,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'thumbnail': thumbnail,
      'brandName': brandName,
      'categoryName': categoryName,
      'subCategoryName': subCategoryName,
      'rating': rating,
      'type': type,
      'bulkPricing': bulkPricing.map((e) => e.toJson()).toList(),
      'mrp': mrp,
      'priceType': priceType,
      'sellingPrice': sellingPrice,
      'gstPercentage': gstPercentage,
      'itemCount': itemCount,
      'stockQuantity': stockQuantity,
    };
  }
}

class BestSellerBulkPricingModel {
  final int minQty;
  final double price;

  const BestSellerBulkPricingModel({required this.minQty, required this.price});

  factory BestSellerBulkPricingModel.fromJson(Map<String, dynamic> json) {
    return BestSellerBulkPricingModel(
      minQty: (json['minQty'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'minQty': minQty, 'price': price};
  }
}

class BestSellersMetaModel {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const BestSellersMetaModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory BestSellersMetaModel.fromJson(Map<String, dynamic> json) {
    return BestSellersMetaModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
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
