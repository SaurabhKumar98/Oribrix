import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';

class DiscoverProductsRemoteDatasourceImpl extends BaseRemoteDatasource
    implements DiscoverProductsRemoteDatasource {
  final ApiClient apiClient;

  DiscoverProductsRemoteDatasourceImpl(this.apiClient);

  @override
  Future<DiscoverSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    int page = 1,
    int limit = 10,
  }) {
    return apiClient.get(
      url: ApiConstants.getSubCategories,
      queryParameters: {'categoryId': categoryId, 'page': page, 'limit': limit},
      parser: DiscoverSubCategoryResponseModel.fromJson,
    );
  }

  @override
  Future<DiscoverProductResponseModel> getProducts({
    String? subCategoryId,
    String? categoryId,
    int page = 1,
    int limit = 10,
  }) {

    return apiClient.get(
      url: ApiConstants.getProducts,
      queryParameters: {
        if (subCategoryId != null && subCategoryId.isNotEmpty)
          'subCategoryId': subCategoryId,
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        'page': page,
        'limit': limit,
      },
      parser: DiscoverProductResponseModel.fromJson,
    );
  }
}
