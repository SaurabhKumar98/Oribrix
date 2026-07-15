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
}

class ProductDetailsModel {
  final String listingId;
  final ProductModel product;
  final PricingModel pricing;
  final InventoryModel inventory;
  final SellerModel seller;
  final WarehouseModel warehouse;

  const ProductDetailsModel({
    required this.listingId,
    required this.product,
    required this.pricing,
    required this.inventory,
    required this.seller,
    required this.warehouse,
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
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
      'listingId': listingId,
      'product': product.toJson(),
      'pricing': pricing.toJson(),
      'inventory': inventory.toJson(),
      'seller': seller.toJson(),
      'warehouse': warehouse.toJson(),
    };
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
      images: (json['images'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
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
}

class ProductAttributeModel {
  final String name;
  final String value;

  const ProductAttributeModel({
    required this.name,
    required this.value,
  });

  factory ProductAttributeModel.fromJson(Map<String, dynamic> json) {
    return ProductAttributeModel(
      name: json['name']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'value': value,
    };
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
    return {
      'vendorId': vendorId,
      'name': name,
      'isKycVerified': isKycVerified,
    };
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
}