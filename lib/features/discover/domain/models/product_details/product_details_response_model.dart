class ProductDetailsResponseModel {
  final bool success;
  final String message;
  final ProductDetailsModel? data;

  const ProductDetailsResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory ProductDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: json["data"] == null
          ? null
          : ProductDetailsModel.fromJson(json["data"]),
    );
  }
}

class ProductDetailsModel {
  final int cartCount;
  final int itemCount;
  final double itemTotalCount;

  final double mrp;
  final double sellingPrice;

  final String priceType;
  final int gstPercentage;
  final String rating;

  final bool bestSeller;
  final bool expressDelivery;

  final ProductModel product;

  final List<BulkPricingModel> bulkPricing;

  final List<SimilarProductModel> similarProducts;
  final int stockQuantity;

  const ProductDetailsModel({
    required this.cartCount,
    required this.itemCount,
    required this.itemTotalCount,
    required this.mrp,
    required this.sellingPrice,
    required this.priceType,
    required this.gstPercentage,
    required this.rating,
    required this.bestSeller,
    required this.expressDelivery,
    required this.product,
    this.bulkPricing = const [],
    this.similarProducts = const [],
    required this.stockQuantity,
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
      cartCount: (json["cartCount"] as num?)?.toInt() ?? 0,

      itemCount: (json["itemCount"] as num?)?.toInt() ?? 0,

      itemTotalCount: (json["itemTotalAmount"] as num?)?.toDouble() ?? 0,

      mrp: double.tryParse(json["mrp"]?.toString() ?? "") ?? 0,

      sellingPrice:
          double.tryParse(json["sellingPrice"]?.toString() ?? "") ?? 0,

      priceType: json["priceType"]?.toString() ?? "",

      gstPercentage: (json["gstPercentage"] as num?)?.toInt() ?? 0,

      rating: json["rating"]?.toString() ?? "",

      expressDelivery: json["expressDelivery"] ?? false,

      bestSeller: json["bestSeller"] ?? false,

      product: ProductModel.fromJson(json["product"] ?? {}),

      bulkPricing: (json["bulkPricing"] as List<dynamic>? ?? [])
          .map((e) => BulkPricingModel.fromJson(e))
          .toList(),

      similarProducts: (json["similerproduct"] as List<dynamic>? ?? [])
          .map((e) => SimilarProductModel.fromJson(e))
          .toList(),
      stockQuantity: (json["stockQuantity"] as num?)?.toInt() ?? 0,
    );
  }

  ProductDetailsModel copyWith({
    int? cartCount,
    int? itemCount,
    double? itemTotalCount,
    double? mrp,
    double? sellingPrice,
    String? priceType,
    int? gstPercentage,
    String? rating,
    bool? expressDelivery,
    bool? bestSeller,
    ProductModel? product,
    List<BulkPricingModel>? bulkPricing,
    List<SimilarProductModel>? similarProducts,
    int? stockQuantity,
  }) {
    return ProductDetailsModel(
      cartCount: cartCount ?? this.cartCount,
      itemCount: itemCount ?? this.itemCount,
      itemTotalCount: itemTotalCount ?? this.itemTotalCount,
      mrp: mrp ?? this.mrp,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      priceType: priceType ?? this.priceType,
      gstPercentage: gstPercentage ?? this.gstPercentage,
      rating: rating ?? this.rating,
      bestSeller: bestSeller ?? this.bestSeller,
      expressDelivery: expressDelivery ?? this.expressDelivery,
      product: product ?? this.product,
      bulkPricing: bulkPricing ?? this.bulkPricing,
      similarProducts: similarProducts ?? this.similarProducts,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }
}

class ProductModel {
  final String name;
  final String description;
  final String thumbnail;
  final List<String> images;
  final String brand;
  final String brandId;
  final String category;
  final String subCategory;
  final List<ProductAttributeModel> attributes;

  const ProductModel({
    required this.name,
    required this.description,
    required this.thumbnail,
    required this.images,
    required this.brand,
    required this.brandId,
    required this.category,
    required this.subCategory,
    required this.attributes,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      name: json["name"] ?? "",
      description: json["description"] ?? "",
      thumbnail: json["thumbnail"] ?? "",
      images: List<String>.from(json["images"] ?? const []),
      brand: json["brand"] ?? "",
      brandId: json["brandId"] ?? "",
      category: json["category"] ?? "",
      subCategory: json["subCategory"] ?? "",
      attributes: (json["attributes"] as List<dynamic>? ?? [])
          .map((e) => ProductAttributeModel.fromJson(e))
          .toList(),
    );
  }

  ProductModel copyWith({
    String? name,
    String? description,
    String? thumbnail,
    List<String>? images,
    String? brand,
    String? brandId,
    String? category,
    String? subCategory,
    List<ProductAttributeModel>? attributes,
  }) {
    return ProductModel(
      name: name ?? this.name,
      description: description ?? this.description,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
      brand: brand ?? this.brand,
      brandId: brandId ?? this.brandId,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      attributes: attributes ?? this.attributes,
    );
  }
}

class ProductAttributeModel {
  final String name;
  final String value;

  const ProductAttributeModel({required this.name, required this.value});

  factory ProductAttributeModel.fromJson(Map<String, dynamic> json) {
    return ProductAttributeModel(
      name: json["name"] ?? "",
      value: json["value"] ?? "",
    );
  }
}

class BulkPricingModel {
  final int minQty;
  final double price;

  const BulkPricingModel({required this.minQty, required this.price});

  factory BulkPricingModel.fromJson(Map<String, dynamic> json) {
    return BulkPricingModel(
      minQty: (json["minQty"] as num?)?.toInt() ?? 0,
      price: double.tryParse(json["price"]?.toString() ?? "") ?? 0,
    );
  }
}

class SimilarProductModel {
  final String productId;
  final String name;
  final String thumbnail;
  final String brandName;
  final String categoryName;
  final String subCategoryName;
  final String rating;

  final List<BulkPricingModel> bulkPricing;

  final double mrp;
  final String priceType;
  final double sellingPrice;
  final int gstPercentage;
  final int itemCount;
  final int stockQuantity;

  const SimilarProductModel({
    required this.productId,
    required this.name,
    required this.thumbnail,
    required this.brandName,
    required this.categoryName,
    required this.subCategoryName,
    required this.rating,
    required this.bulkPricing,
    required this.mrp,
    required this.priceType,
    required this.sellingPrice,
    required this.gstPercentage,
    required this.itemCount,
    required this.stockQuantity,
  });

  factory SimilarProductModel.fromJson(Map<String, dynamic> json) {
    return SimilarProductModel(
      productId: json["productId"]?.toString() ?? "",

      name: json["name"]?.toString() ?? "",

      thumbnail: json["thumbnail"]?.toString() ?? "",

      brandName: json["brandName"]?.toString() ?? "",

      categoryName: json["categoryName"]?.toString() ?? "",

      subCategoryName: json["subCategoryName"]?.toString() ?? "",

      rating: json["rating"]?.toString() ?? "",

      bulkPricing: (json["bulkPricing"] as List<dynamic>? ?? [])
          .map((e) => BulkPricingModel.fromJson(e))
          .toList(),

      mrp: double.tryParse(json["mrp"]?.toString() ?? "") ?? 0,

      priceType: json["priceType"]?.toString() ?? "",

      sellingPrice:
          double.tryParse(json["sellingPrice"]?.toString() ?? "") ?? 0,

      gstPercentage: (json["gstPercentage"] as num?)?.toInt() ?? 0,

      itemCount: (json["itemCount"] as num?)?.toInt() ?? 0,
      stockQuantity: (json["stockQuantity"] as num?)?.toInt() ?? 0,
    );
  }

  SimilarProductModel copyWith({
    String? productId,
    String? name,
    String? thumbnail,
    String? brandName,
    String? categoryName,
    String? subCategoryName,
    String? rating,
    List<BulkPricingModel>? bulkPricing,
    double? mrp,
    String? priceType,
    double? sellingPrice,
    int? gstPercentage,
    int? itemcount,
    int? stockQuantity,
  }) {
    return SimilarProductModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      thumbnail: thumbnail ?? this.thumbnail,
      brandName: brandName ?? this.brandName,
      categoryName: categoryName ?? this.categoryName,
      subCategoryName: subCategoryName ?? this.subCategoryName,
      rating: rating ?? this.rating,
      bulkPricing: bulkPricing ?? this.bulkPricing,
      mrp: mrp ?? this.mrp,
      priceType: priceType ?? this.priceType,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      gstPercentage: gstPercentage ?? this.gstPercentage,
      itemCount: itemcount ?? this.itemCount,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }
}
