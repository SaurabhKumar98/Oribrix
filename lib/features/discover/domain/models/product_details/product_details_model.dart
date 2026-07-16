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
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null
          ? ProductDetailsModel.fromJson(json['data'])
          : null,
    );
  }

  ProductDetailsResponseModel copyWith({
    bool? success,
    String? message,
    ProductDetailsModel? data,
  }) {
    return ProductDetailsResponseModel(
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}

class ProductDetailsModel {
  final int cartCount;
  final String listingId;
  final ProductModel product;
  final PricingModel pricing;
  final InventoryModel inventory;
  final SellerModel seller;
  final WarehouseModel warehouse;

  const ProductDetailsModel({
    required this.cartCount,
    required this.listingId,
    required this.product,
    required this.pricing,
    required this.inventory,
    required this.seller,
    required this.warehouse,
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
      cartCount: json['cartCount'] ?? 0,
      listingId: json['listingId']?.toString() ?? '',
      product: ProductModel.fromJson(json['product'] ?? {}),
      pricing: PricingModel.fromJson(json['pricing'] ?? {}),
      inventory: InventoryModel.fromJson(json['inventory'] ?? {}),
      seller: SellerModel.fromJson(json['seller'] ?? {}),
      warehouse: WarehouseModel.fromJson(json['warehouse'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cartCount': cartCount,
      'listingId': listingId,
      'product': product.toJson(),
      'pricing': pricing.toJson(),
      'inventory': inventory.toJson(),
      'seller': seller.toJson(),
      'warehouse': warehouse.toJson(),
    };
  }

  ProductDetailsModel copyWith({
    int? cartCount,
    String? listingId,
    ProductModel? product,
    PricingModel? pricing,
    InventoryModel? inventory,
    SellerModel? seller,
    WarehouseModel? warehouse,
  }) {
    return ProductDetailsModel(
      cartCount: cartCount ?? this.cartCount,
      listingId: listingId ?? this.listingId,
      product: product ?? this.product,
      pricing: pricing ?? this.pricing,
      inventory: inventory ?? this.inventory,
      seller: seller ?? this.seller,
      warehouse: warehouse ?? this.warehouse,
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
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      images: (json['images'] as List? ?? []).map((e) => e.toString()).toList(),
      brand: json['brand']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      subCategory: json['subCategory']?.toString() ?? '',
      attributes: (json['attributes'] as List? ?? [])
          .map((e) => ProductAttributeModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'thumbnail': thumbnail,
      'images': images,
      'brand': brand,
      'category': category,
      'subCategory': subCategory,
      'attributes': attributes.map((e) => e.toJson()).toList(),
    };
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
      name: json['name']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'value': value};
  }

  ProductAttributeModel copyWith({
  String? name,
  String? value,
}) {
  return ProductAttributeModel(
    name: name ?? this.name,
    value: value ?? this.value,
  );
}
}

class PricingModel {
  final double mrp;
  final double sellingPrice;
  final double discountPercentage;

  const PricingModel({
    required this.mrp,
    required this.sellingPrice,
    required this.discountPercentage,
  });

  factory PricingModel.fromJson(Map<String, dynamic> json) {
    return PricingModel(
      mrp: (json['mrp'] ?? 0).toDouble(),
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mrp': mrp,
      'sellingPrice': sellingPrice,
      'discountPercentage': discountPercentage,
    };
  }

  PricingModel copyWith({
  double? mrp,
  double? sellingPrice,
  double? discountPercentage,
}) {
  return PricingModel(
    mrp: mrp ?? this.mrp,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    discountPercentage:
        discountPercentage ?? this.discountPercentage,
  );
}
}

class InventoryModel {
  final int stockQuantity;
  final int minOrderQuantity;
  final String status;

  const InventoryModel({
    required this.stockQuantity,
    required this.minOrderQuantity,
    required this.status,
  });

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      stockQuantity: json['stockQuantity'] ?? 0,
      minOrderQuantity: json['minOrderQuantity'] ?? 0,
      status: json['status']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stockQuantity': stockQuantity,
      'minOrderQuantity': minOrderQuantity,
      'status': status,
    };
  }

  InventoryModel copyWith({
  int? stockQuantity,
  int? minOrderQuantity,
  String? status,
}) {
  return InventoryModel(
    stockQuantity: stockQuantity ?? this.stockQuantity,
    minOrderQuantity:
        minOrderQuantity ?? this.minOrderQuantity,
    status: status ?? this.status,
  );
}
}

class SellerModel {
  final String vendorId;
  final String name;
  final bool isKycVerified;

  const SellerModel({
    required this.vendorId,
    required this.name,
    required this.isKycVerified,
  });

  factory SellerModel.fromJson(Map<String, dynamic> json) {
    return SellerModel(
      vendorId: json['vendorId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isKycVerified: json['isKycVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'vendorId': vendorId, 'name': name, 'isKycVerified': isKycVerified};
  }

  SellerModel copyWith({
  String? vendorId,
  String? name,
  bool? isKycVerified,
}) {
  return SellerModel(
    vendorId: vendorId ?? this.vendorId,
    name: name ?? this.name,
    isKycVerified:
        isKycVerified ?? this.isKycVerified,
  );
}
}

class WarehouseModel {
  final String warehouseId;
  final String name;
  final String address;
  final String operatingHours;
  const WarehouseModel({
    required this.warehouseId,
    required this.name,
    required this.address,
    required this.operatingHours,
  });

  factory WarehouseModel.fromJson(Map<String, dynamic> json) {
    return WarehouseModel(
      warehouseId: json['warehouseId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      operatingHours: json['operatingHours']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'warehouseId': warehouseId,
      'name': name,
      'address': address,
      'operatingHours': operatingHours,
    };
  }

  WarehouseModel copyWith({
  String? warehouseId,
  String? name,
  String? address,
  String? operatingHours,
}) {
  return WarehouseModel(
    warehouseId: warehouseId ?? this.warehouseId,
    name: name ?? this.name,
    address: address ?? this.address,
    operatingHours:
        operatingHours ?? this.operatingHours,
  );
}
}
