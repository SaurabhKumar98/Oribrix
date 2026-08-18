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

  final ProductModel product;

  final List<BulkPricingModel> bulkPricing;
  // final List<ProductReviewModel> reviews;

  const ProductDetailsModel({
    required this.cartCount,
    required this.itemCount,
    required this.itemTotalCount,
    required this.mrp,
    required this.sellingPrice,
    required this.priceType,
    required this.gstPercentage,
    required this.rating,
    required this.product,
    this.bulkPricing = const [],
    // this.reviews = const [],
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
      cartCount: (json["cartCount"] as num?)?.toInt() ?? 0,
      itemCount: (json["itemCount"] as num?)?.toInt() ?? 0,
      itemTotalCount: (json["itemTotalAmount"] as num?)?.toDouble() ?? 0,
      mrp: (json["mrp"] as num?)?.toDouble() ?? 0,
      sellingPrice: (json["sellingPrice"] as num?)?.toDouble() ?? 0,
      priceType: json["priceType"] ?? "",
      gstPercentage: (json["gstPercentage"] as num?)?.toInt() ?? 0,
      rating: json["rating"]?.toString() ?? "",
      product: ProductModel.fromJson(json["product"] ?? {}),
      bulkPricing: (json["bulkPricing"] as List<dynamic>? ?? [])
          .map((e) => BulkPricingModel.fromJson(e))
          .toList(),

      // reviews: (json["reviews"] as List<dynamic>? ?? [])
      //     .map((e) => ProductReviewModel.fromJson(e))
      //     .toList(),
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
    ProductModel? product,
    List<BulkPricingModel>? bulkPricing,
    // List<ProductReviewModel>? reviews,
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
      product: product ?? this.product,
      bulkPricing: bulkPricing ?? this.bulkPricing,
      // reviews: reviews ?? this.reviews,
    );
  }
}

class ProductModel {
  final String name;
  final String description;
  final String thumbnail;
  final List<String> images;
  final String brand;
  final String category;
  final String subCategory;
  final List<ProductAttributeModel> attributes;

  const ProductModel({
    required this.name,
    required this.description,
    required this.thumbnail,
    required this.images,
    required this.brand,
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
      price: (json["price"] as num?)?.toDouble() ?? 0,
    );
  }
}

// class ProductReviewModel {
//   final String name;
//   final String rating;
//   final String comment;
//   final String profileImg;

//   const ProductReviewModel({
//     required this.name,
//     required this.rating,
//     required this.comment,
//     required this.profileImg,
//   });

//   factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
//     return ProductReviewModel(
//       name: json["name"] ?? "",
//       rating: json["rating"]?.toString() ?? "",
//       comment: json["comment"] ?? "",
//       profileImg: json["profileImg"] ?? "",
//     );
//   }
// }
