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
  final String vendorProductId;
  final String warehouseId;

  final int cartCount;
  final int itemCount;
  final double itemTotalCount;

  final double mrp;
  final double sellingPrice;

  /// Price including GST (API: `price`), e.g. 118.
  final double price;

  /// Price before GST (API: `basePrice`), e.g. 100.
  final double basePrice;

  /// GST amount per unit (API: `productGstAmount`), e.g. 18.
  final double gstAmount;

  final String priceType;
  final String unit;
  final int gstPercentage;
  final String rating;

  final bool bestSeller;
  final bool expressDelivery;

  final ProductModel product;

  final List<BulkPricingModel> bulkPricing;

  final List<SimilarProductModel> similarProducts;
  final int stockQuantity;

  const ProductDetailsModel({
    this.vendorProductId = '',
    this.warehouseId = '',
    required this.cartCount,
    required this.itemCount,
    required this.itemTotalCount,
    required this.mrp,
    required this.sellingPrice,
    this.price = 0,
    this.basePrice = 0,
    this.gstAmount = 0,
    required this.priceType,
    this.unit = '',
    required this.gstPercentage,
    required this.rating,
    required this.bestSeller,
    required this.expressDelivery,
    required this.product,
    this.bulkPricing = const [],
    this.similarProducts = const [],
    required this.stockQuantity,
  });

  /// Unit from the top level, falling back to the product's unit.
  String get displayUnit => unit.isNotEmpty ? unit : product.unit;

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    final double parsedSelling =
        double.tryParse(json["sellingPrice"]?.toString() ?? "") ?? 0;
    final double parsedBase =
        double.tryParse(json["basePrice"]?.toString() ?? "") ?? parsedSelling;

    return ProductDetailsModel(
      vendorProductId: json["vendorProductId"]?.toString() ?? "",
      warehouseId: json["warehouseId"]?.toString() ?? "",
      cartCount: (json["cartCount"] as num?)?.toInt() ?? 0,
      itemCount: (json["itemCount"] as num?)?.toInt() ?? 0,
      itemTotalCount: (json["itemTotalAmount"] as num?)?.toDouble() ?? 0,
      mrp: double.tryParse(json["mrp"]?.toString() ?? "") ?? 0,
      sellingPrice: parsedSelling,
      price: double.tryParse(json["price"]?.toString() ?? "") ?? 0,
      basePrice: parsedBase,
      gstAmount:
          double.tryParse(json["productGstAmount"]?.toString() ?? "") ?? 0,
      priceType: json["priceType"]?.toString() ?? "",
      unit: json["unit"]?.toString() ?? "",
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
    String? vendorProductId,
    String? warehouseId,
    int? cartCount,
    int? itemCount,
    double? itemTotalCount,
    double? mrp,
    double? sellingPrice,
    double? price,
    double? basePrice,
    double? gstAmount,
    String? priceType,
    String? unit,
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
      vendorProductId: vendorProductId ?? this.vendorProductId,
      warehouseId: warehouseId ?? this.warehouseId,
      cartCount: cartCount ?? this.cartCount,
      itemCount: itemCount ?? this.itemCount,
      itemTotalCount: itemTotalCount ?? this.itemTotalCount,
      mrp: mrp ?? this.mrp,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      price: price ?? this.price,
      basePrice: basePrice ?? this.basePrice,
      gstAmount: gstAmount ?? this.gstAmount,
      priceType: priceType ?? this.priceType,
      unit: unit ?? this.unit,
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
  final String unit;
  final List<ProductAttributeModel> attributes;

  /// Variant-style attributes (e.g. Colour: blue). Can hold one or many.
  final List<AdditionalAttributeModel> additionalAttributes;

  const ProductModel({
    required this.name,
    required this.description,
    required this.thumbnail,
    required this.images,
    required this.brand,
    required this.brandId,
    required this.category,
    required this.subCategory,
    this.unit = '',
    required this.attributes,
    this.additionalAttributes = const [],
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
      unit: json["unit"]?.toString() ?? "",
      attributes: (json["attributes"] as List<dynamic>? ?? [])
          .map((e) => ProductAttributeModel.fromJson(e))
          .toList(),
      additionalAttributes: AdditionalAttributeModel.parseMany(
        json["additionalAttributes"] ?? json["additionalAttribute"],
      ),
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
    String? unit,
    List<ProductAttributeModel>? attributes,
    List<AdditionalAttributeModel>? additionalAttributes,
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
      unit: unit ?? this.unit,
      attributes: attributes ?? this.attributes,
      additionalAttributes: additionalAttributes ?? this.additionalAttributes,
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

class AdditionalAttributeModel {
  final String name;
  final String value;
  final String image;

  /// Set when the backend links this variant to its own listing.
  final String? productId;

  /// Optional per-variant info (null when the backend doesn't send it).
  final double? sellingPrice;
  final double? mrp;
  final int? stockQuantity;

  const AdditionalAttributeModel({
    required this.name,
    required this.value,
    this.image = '',
    this.productId,
    this.sellingPrice,
    this.mrp,
    this.stockQuantity,
  });

  factory AdditionalAttributeModel.fromJson(Map<String, dynamic> json) {
    final id = (json["vendorProductId"] ?? json["productId"] ?? json["id"])
        ?.toString();

    return AdditionalAttributeModel(
      name: json["name"]?.toString() ?? "",
      value: json["value"]?.toString() ?? "",
      image: json["image"]?.toString() ?? "",
      productId: (id == null || id.isEmpty) ? null : id,
      sellingPrice: double.tryParse(
        (json["sellingPrice"] ?? json["price"])?.toString() ?? "",
      ),
      mrp: double.tryParse(json["mrp"]?.toString() ?? ""),
      stockQuantity: (json["stockQuantity"] as num?)?.toInt(),
    );
  }

  /// Accepts a single object or a list of objects.
  static List<AdditionalAttributeModel> parseMany(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) =>
              AdditionalAttributeModel.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.value.isNotEmpty)
          .toList();
    }
    if (raw is Map) {
      final item =
          AdditionalAttributeModel.fromJson(Map<String, dynamic>.from(raw));
      return item.value.isEmpty ? const [] : [item];
    }
    return const [];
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