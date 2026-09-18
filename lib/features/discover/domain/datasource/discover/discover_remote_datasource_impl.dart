import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';

class DiscoverRemoteDatasourceImpl extends BaseRemoteDatasource
    implements DiscoverRemoteDatasource {
  final ApiClient apiClient;

  DiscoverRemoteDatasourceImpl(this.apiClient);

  @override
  Future<DiscoverResponseModel> getDiscoverData({
    String? name,
    int page = 1,
  }) async {
    return apiClient.get(
      url: ApiConstants.discover,
      parser: DiscoverResponseModel.fromJson,
      queryParameters: {
        if (name != null && name.isNotEmpty) 'name': name,
        'page': page,
        'limit': 7,
      },
    );
  }

  @override
  Future<DiscoverProductResponseModel> getProducts({
    String? subCategoryId,
    String? categoryId,
    List<String>? brands,
    int? minPrice,
    int? maxPrice,
    int? rating,
    bool? isExpressDelivery,
    int page = 1,
  }) {
    return apiClient.get(
      url: ApiConstants.getProducts,
      queryParameters: {
        if (subCategoryId != null && subCategoryId.isNotEmpty)
          'subCategoryId': subCategoryId,

        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,

        if (brands != null && brands.isNotEmpty) 'brands': brands,

        if (minPrice != null) 'minPrice': minPrice,

        if (maxPrice != null) 'maxPrice': maxPrice,

        if (rating != null) 'rating': rating,

        if (isExpressDelivery != null) 'expressDelivery': isExpressDelivery,

        'page': page,
        'limit': 6,
      },
      parser: DiscoverProductResponseModel.fromJson,
    );
  }
}
