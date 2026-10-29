import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';

class FilterProductResponseModel {
  final bool success;
  final String message;
  final int total;
  final List<DiscoverProductModel> items;
  final List<BrandModel> brands;

  const FilterProductResponseModel({
    required this.success,
    required this.message,
    required this.total,
    required this.items,
    required this.brands,
  });

  factory FilterProductResponseModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    final rawItems = (data['items'] as List?) ?? const [];

    final seen = <String>{};
    final brands = <BrandModel>[];

    final items = rawItems.whereType<Map>().map((e) {
      final map = Map<String, dynamic>.from(e);

      final brandId = map['brandId']?.toString() ?? '';
      final brandName = map['brand']?.toString() ?? '';
      if (brandId.isNotEmpty && seen.add(brandId)) {
     brands.add(BrandModel(brandId: brandId, brandName: brandName));
      }

      map['productId'] = map['_id'];
      map['itemCount'] = map['itemCount'] ?? 0;
      return DiscoverProductModel.fromJson(map);
    }).toList();

    return FilterProductResponseModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      total: (data['total'] as num?)?.toInt() ?? items.length,
      items: items,
      brands: brands,
    );
  }
}