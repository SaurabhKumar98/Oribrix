import 'package:housizy/features/discover/domain/models/discover/discover_banner_model.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_category_model.dart';

class DiscoverResponseModel {
  final List<DiscoverCategoryModel> categories;
  final DiscoverBannerModel banner;

  const DiscoverResponseModel({required this.categories, required this.banner});

  factory DiscoverResponseModel.fromJson(Map<String, dynamic> json) {
    return DiscoverResponseModel(
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((e) => DiscoverCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      banner: DiscoverBannerModel.fromJson(json['banner'] ?? {}),
    );
  }
}
