import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

class BrandWiseProductsResponseModel extends Equatable {
  final bool success;
  final String message;
  final BrandWiseProductsData data;

  const BrandWiseProductsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory BrandWiseProductsResponseModel.fromJson(Map<String, dynamic> json) {
    return BrandWiseProductsResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: BrandWiseProductsData.fromJson(json['data'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class BrandWiseProductsData extends Equatable {
  final Brand brand;
  final List<Category> availableCategories;
  final List<DiscoverProductModel> products;
  final Pagination pagination;

  const BrandWiseProductsData({
    required this.brand,
    required this.availableCategories,
    required this.products,
    required this.pagination,
  });

  factory BrandWiseProductsData.fromJson(Map<String, dynamic> json) {
    return BrandWiseProductsData(
      brand: Brand.fromJson(json['brand'] ?? {}),
      availableCategories:
          (json['availableCategories'] as List<dynamic>?)
              ?.map((e) => Category.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      products:
          (json['products'] as List<dynamic>?)
              ?.map(
                (e) => DiscoverProductModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [brand, availableCategories, products, pagination];
}

class Brand extends Equatable {
  final String brandId;
  final String name;
  final String slug;

  const Brand({required this.brandId, required this.name, required this.slug});

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      brandId: json['brandId'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'brandId': brandId, 'name': name, 'slug': slug};
  }

  @override
  List<Object?> get props => [brandId, name, slug];
}

class Category extends Equatable {
  final String categoryId;
  final String name;
  final String slug;

  const Category({
    required this.categoryId,
    required this.name,
    required this.slug,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['categoryId'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'categoryId': categoryId, 'name': name, 'slug': slug};
  }

  @override
  List<Object?> get props => [categoryId, name, slug];
}

class Pagination extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const Pagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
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
  List<Object?> get props => [page, limit, total, totalPages];
}
