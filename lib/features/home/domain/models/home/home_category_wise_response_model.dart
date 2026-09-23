import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

class HomeCategoryWiseResponseModel {
  final bool success;
  final String message;
  final List<CategoryWiseProductModel> data;
  final CategoryWiseMetaModel meta;

  const HomeCategoryWiseResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.meta,
  });

  factory HomeCategoryWiseResponseModel.fromJson(Map<String, dynamic> json) {
    return HomeCategoryWiseResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (e) => CategoryWiseProductModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      meta: CategoryWiseMetaModel.fromJson(
        json['meta'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class CategoryWiseProductModel {
  final String categoryId;
  final String categoryName;
  final String categoryImage;
  final int totalProducts;
  final List<DiscoverProductModel> products;

  const CategoryWiseProductModel({
    required this.categoryId,
    required this.categoryName,
    required this.categoryImage,
    required this.totalProducts,
    required this.products,
  });

  factory CategoryWiseProductModel.fromJson(Map<String, dynamic> json) {
    return CategoryWiseProductModel(
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      categoryImage: json['categoryImage'] ?? '',
      totalProducts: json['totalProducts'] ?? 0,
      products:
          (json['products'] as List<dynamic>?)
              ?.map(
                (e) => DiscoverProductModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  CategoryWiseProductModel copyWith({
    String? categoryId,
    String? categoryName,
    String? categoryImage,
    int? totalProducts,
    List<DiscoverProductModel>? products,
  }) {
    return CategoryWiseProductModel(
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryImage: categoryImage ?? this.categoryImage,
      totalProducts: totalProducts ?? this.totalProducts,
      products: products ?? this.products,
    );
  }
}

class CategoryWiseMetaModel {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const CategoryWiseMetaModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory CategoryWiseMetaModel.fromJson(Map<String, dynamic> json) {
    return CategoryWiseMetaModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 0,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}
