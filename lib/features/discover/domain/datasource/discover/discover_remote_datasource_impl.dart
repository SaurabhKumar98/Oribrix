import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover/filter_response_mdels.dart';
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
      url: GuestAccess.isSignedIn
          ? ApiConstants.discover
          : ApiConstants.publicCategories,
      parser: (json) {
        final data = json['data'];
        if (data is List) {
          return DiscoverResponseModel.fromJson({
            ...json,
            'data': {'categories': data},
          });
        }
        return DiscoverResponseModel.fromJson(json);
      },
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

  @override
  Future<FilterOptionsModel> getFilterOptions() {
    return apiClient.get(
      url: ApiConstants.filterOptions,
      parser: FilterOptionsModel.fromJson,
    );
  }

  @override
  Future<FilterProductResponseModel> filterProducts({
    required String category,
    String? categoryId,
    List<String>? brands,
    List<String>? brandIds,
    int? minPrice,
    int? maxPrice,
    int? rating,
    bool? express,
    double? latitude,
    double? longitude,
    String? search,
    String? sortBy,
    int page = 1,
    int limit = 20,
  }) {
    // Pagination + brand go in query params: ?brand=UltraTech&page=1&limit=10
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    if (brands != null && brands.isNotEmpty) {
      query['brand'] = brands.length == 1 ? brands.first : brands.join(',');
    }

    return apiClient.post(
      url: GuestAccess.isSignedIn
          ? ApiConstants.filterProducts
          : ApiConstants.guestApplyFilters,
      queryParameters: query,
      data: {
        'category': category,
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        if (brandIds != null && brandIds.isNotEmpty)
          'brandId': brandIds.length == 1 ? brandIds.first : brandIds,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
        if (latitude != null) 'lat': latitude,
        if (longitude != null) 'lng': longitude,
        if (minPrice != null || maxPrice != null)
          'price': {
            if (minPrice != null) 'min': minPrice,
            if (maxPrice != null) 'max': maxPrice,
          },
        if (rating != null) 'rating': rating,
        'expressDelivery': express == true,
        if (express == true) 'express': true,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (sortBy != null && sortBy.isNotEmpty) 'sortBy': sortBy,
      },
      parser: FilterProductResponseModel.fromJson,
    );
  }
}