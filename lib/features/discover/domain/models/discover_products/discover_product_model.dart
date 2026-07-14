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

  factory DiscoverProductResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiscoverProductResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: DiscoverProductDataModel.fromJson(
        json['data'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
    };
  }

  @override
  List<Object?> get props => [
        success,
        message,
        data,
      ];
}

class DiscoverProductDataModel extends Equatable {
  final List<DiscoverProductModel> products;
  final PaginationModel pagination;

  const DiscoverProductDataModel({
    required this.products,
    required this.pagination,
  });

  factory DiscoverProductDataModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiscoverProductDataModel(
      products: (json['products'] as List<dynamic>? ?? [])
          .map(
            (e) => DiscoverProductModel.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
      pagination: PaginationModel.fromJson(
        json['pagination'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'products': products.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [
        products,
        pagination,
      ];
}

class DiscoverProductModel extends Equatable {
  final String productId;
  final String name;
  final String slug;
  final String brandName;
  final String categoryName;
  final String subCategoryName;
  final List<WarehouseModel> warehouses;

  const DiscoverProductModel({
    required this.productId,
    required this.name,
    required this.slug,
    required this.brandName,
    required this.categoryName,
    required this.subCategoryName,
    required this.warehouses,
  });

  factory DiscoverProductModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DiscoverProductModel(
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      brandName: json['brandName'] ?? '',
      categoryName: json['categoryName'] ?? '',
      subCategoryName: json['subCategoryName'] ?? '',
      warehouses: (json['warehouses'] as List<dynamic>? ?? [])
          .map(
            (e) => WarehouseModel.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'slug': slug,
      'brandName': brandName,
      'categoryName': categoryName,
      'subCategoryName': subCategoryName,
      'warehouses': warehouses.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
        productId,
        name,
        slug,
        brandName,
        categoryName,
        subCategoryName,
        warehouses,
      ];
}

class WarehouseModel extends Equatable {
  final String listingId;
  final String vendorId;
  final String vendorName;
  final String warehouseName;
  final String warehouseAddress;
  final double mrp;
  final double sellingPrice;
  final int stockQuantity;
  final int minOrderQuantity;

  const WarehouseModel({
    required this.listingId,
    required this.vendorId,
    required this.vendorName,
    required this.warehouseName,
    required this.warehouseAddress,
    required this.mrp,
    required this.sellingPrice,
    required this.stockQuantity,
    required this.minOrderQuantity,
  });

  factory WarehouseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return WarehouseModel(
      listingId: json['listingId'] ?? '',
      vendorId: json['vendorId'] ?? '',
      vendorName: json['vendorName'] ?? '',
      warehouseName: json['warehouseName'] ?? '',
      warehouseAddress: json['warehouseAddress'] ?? '',
      mrp: (json['mrp'] ?? 0).toDouble(),
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
      stockQuantity: json['stockQuantity'] ?? 0,
      minOrderQuantity: json['minOrderQuantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'listingId': listingId,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'warehouseName': warehouseName,
      'warehouseAddress': warehouseAddress,
      'mrp': mrp,
      'sellingPrice': sellingPrice,
      'stockQuantity': stockQuantity,
      'minOrderQuantity': minOrderQuantity,
    };
  }

  @override
  List<Object?> get props => [
        listingId,
        vendorId,
        vendorName,
        warehouseName,
        warehouseAddress,
        mrp,
        sellingPrice,
        stockQuantity,
        minOrderQuantity,
      ];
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

  factory PaginationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PaginationModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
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

  @override
  List<Object?> get props => [
        page,
        limit,
        total,
        totalPages,
      ];
}