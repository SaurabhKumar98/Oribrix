import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

class DiscoverProductResponseModel extends Equatable {
  final bool success;
  final String message;
  final DiscoverProductDataModel data;

  const DiscoverProductResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory DiscoverProductResponseModel.fromJson(Map<String, dynamic> json) {
    return DiscoverProductResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: DiscoverProductDataModel.fromPayload(
        json['data'],
        meta: json['meta'] ?? json['pagination'],
      ),
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class DiscoverProductDataModel extends Equatable {
  final List<DiscoverProductModel> products;
  final List<BrandModel> brands;
  final PaginationModel pagination;

  const DiscoverProductDataModel({
    required this.products,
    required this.brands,
    required this.pagination,
  });

  factory DiscoverProductDataModel.fromJson(Map<String, dynamic> json) {
    return DiscoverProductDataModel(
      products: _productsFrom(json['products']),
      brands: (json['brands'] as List<dynamic>? ?? [])
          .map(
            (e) => BrandModel.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      pagination: PaginationModel.fromJson(
        _asMap(json['pagination']),
      ),
    );
  }

  /// Signed-in search returns `{products, brands, pagination}`.
  /// Guest category-wise returns a list of categories, each with `products`,
  /// and page info in the top-level `meta`.
  factory DiscoverProductDataModel.fromPayload(dynamic raw, {dynamic meta}) {
    if (raw is List) {
      final products = <DiscoverProductModel>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final nested = map['products'];
        if (nested is List) {
          products.addAll(_productsFrom(nested));
        } else if (map['productId'] != null) {
          products.add(DiscoverProductModel.fromJson(map));
        }
      }
      return DiscoverProductDataModel(
        products: products,
        brands: const [],
        pagination: PaginationModel.fromJson(_asMap(meta)),
      );
    }

    return DiscoverProductDataModel.fromJson(_asMap(raw));
  }

  @override
  List<Object?> get props => [products, brands, pagination];
}

class BrandModel extends Equatable {
  final String brandId;
  final String brandName;

  const BrandModel({required this.brandId, required this.brandName});

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      brandId: json['brandId'] ?? '',
      brandName: json['brandName'] ?? '',
    );
  }

  @override
  List<Object?> get props => [brandId, brandName];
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

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: _toInt(json['page'], 1),
      limit: _toInt(json['limit'], 10),
      total: _toInt(json['total'], 0),
      totalPages: _toInt(json['totalPages'], 1),
    );
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages];
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<DiscoverProductModel> _productsFrom(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((e) => DiscoverProductModel.fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

int _toInt(dynamic value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
