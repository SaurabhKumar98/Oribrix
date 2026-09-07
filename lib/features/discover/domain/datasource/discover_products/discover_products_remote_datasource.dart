import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';

abstract class DiscoverProductsRemoteDatasource {
  Future<DiscoverSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    int page = 1,
  });

  Future<DiscoverProductResponseModel> getProducts({
    String? subCategoryId,
    String? categoryId,
    List<String>? brands,
    int? minPrice,
    int? maxPrice,
    int? rating,
    bool? isExpressDelivery,
    int page = 1,
  });
}
