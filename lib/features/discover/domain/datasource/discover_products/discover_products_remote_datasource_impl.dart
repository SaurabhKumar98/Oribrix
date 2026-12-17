import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';

class DiscoverProductsRemoteDatasourceImpl extends BaseRemoteDatasource
    implements DiscoverProductsRemoteDatasource {
  final ApiClient apiClient;

  DiscoverProductsRemoteDatasourceImpl(this.apiClient);

  @override
  Future<DiscoverSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    int page = 1,
  }) {
    return apiClient.get(
      url: ApiConstants.getSubCategories,
      queryParameters: {'categoryId': categoryId, 'page': page, 'limit': 10},
      parser: DiscoverSubCategoryResponseModel.fromJson,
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
    final guestCategory =
        !GuestAccess.isSignedIn &&
        categoryId != null &&
        categoryId.isNotEmpty;
    return apiClient.get(
      url: guestCategory
          ? ApiConstants.categoryWiseProducts
          : ApiConstants.getProducts,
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
        'limit': 10,
      },
      parser: DiscoverProductResponseModel.fromJson,
    );
  }
}
