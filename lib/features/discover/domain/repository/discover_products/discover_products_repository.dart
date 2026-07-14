import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';

abstract class DiscoverProductsRepository {
  Future<DiscoverSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    int page = 1,
    int limit = 10,
  });

  Future<DiscoverProductResponseModel> getProducts({
    String? subCategoryId,
    String? categoryId,
    int page = 1,
    int limit = 10,
  });
}
