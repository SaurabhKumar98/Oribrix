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
  final String vendorProductId;
  final String name;
  final String description;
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
  final bool isOutOfStock;
  final int totalSold;

  const BestSellerProduct({
    required this.productId,
    this.vendorProductId = '',
    required this.name,
    this.description = '',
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
    this.isOutOfStock = false,
    this.totalSold = 0,
  });

  factory BestSellerProduct.fromJson(Map<String, dynamic> json) {
    return BestSellerProduct(
      productId: json['productId']?.toString() ?? '',
      vendorProductId: json['vendorProductId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      // old best-sellers API sends "thumbnail", the /home API sends "image"
      thumbnail:
          (json['thumbnail'] ?? json['image'])?.toString() ?? '',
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
      stockQuantity: _stockOf(json),
      isOutOfStock: _outOfStock(json),
      totalSold: (json['totalSold'] as num?)?.toInt() ?? 0,
    );
  }

  BestSellerProduct copyWith({
    String? productId,
    String? vendorProductId,
    String? name,
    String? description,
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
    bool? isOutOfStock,
    int? totalSold,
  }) {
    return BestSellerProduct(
      productId: productId ?? this.productId,
      vendorProductId: vendorProductId ?? this.vendorProductId,
      name: name ?? this.name,
      description: description ?? this.description,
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
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      totalSold: totalSold ?? this.totalSold,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'vendorProductId': vendorProductId,
      'name': name,
      'description': description,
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
      'totalSold': totalSold,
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

int _stockOf(Map<String, dynamic> json) {
  for (final key in const [
    'stockQuantity',
    'stock',
    'availableStock',
    'availableQuantity',
  ]) {
    final value = json[key];
    if (value == null) continue;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
  return 0;
}

bool _outOfStock(Map<String, dynamic> json) {
  final flag = json['isOutOfStock'] ?? json['outOfStock'];
  if (flag is bool) return flag;
  if (json['inStock'] == false || json['isInStock'] == false) return true;
  final status = (json['stockStatus'] ?? json['availability'])
      ?.toString()
      .toLowerCase();
  if (status != null &&
      (status.contains('out of stock') || status == 'unavailable')) {
    return true;
  }
  final hasStock = [
    'stockQuantity',
    'stock',
    'availableStock',
    'availableQuantity',
  ].any((key) => json[key] != null);
  if (!hasStock) return false;
  return _stockOf(json) <= 0;
}