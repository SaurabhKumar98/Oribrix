import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/search/domain/datasource/search_remote_datasource.dart';
import 'package:housizy/features/search/domain/models/search_response_model.dart';

Map<String, dynamic> _homeSearchJson(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is! Map) return json;
  final map = Map<String, dynamic>.from(data);
  final productsPage = map['productsPagination'];
  if (productsPage is Map) {
    map['pagination'] = Map<String, dynamic>.from(productsPage);
  } else if (map['pagination'] is Map) {
    final page = Map<String, dynamic>.from(map['pagination'] as Map);
    final current = page['page'] is num ? (page['page'] as num).toInt() : 1;
    page['totalPages'] = page['hasNextPage'] == true ? current + 1 : current;
    map['pagination'] = page;
  }
  return {...json, 'data': map};
}

class SearchRemoteDatasourceImpl implements SearchRemoteDatasource {
  final ApiClient apiClient;

  SearchRemoteDatasourceImpl(this.apiClient);

  @override
  Future<SearchResponseModel> getSearchProducts({
    required String searchQuery,
    int page = 1,
    int limit = 12,
  }) {
    final query = searchQuery.trim();
    if (query.isEmpty) {
      return apiClient.get(
        url: ApiConstants.searchProducts,
        queryParameters: {'q': '', 'page': page, 'limit': limit},
        parser: SearchResponseModel.fromJson,
      );
    }

    final firstPage = page <= 1;
    return apiClient.get(
      url: firstPage ? ApiConstants.home : ApiConstants.homeFeed,
      queryParameters: {
        if (firstPage) 'view': 'initial',
        if (!firstPage) 'page': page,
        'limit': limit,
        'rmcLimit': 4,
        'q': query,
      },
      parser: (json) => SearchResponseModel.fromJson(_homeSearchJson(json)),
    );
  }

  @override
  Future<GeneralModel> clearSearchHistory() {
    return apiClient.delete(
      url: ApiConstants.clearSearchHistory,
      parser: GeneralModel.fromJson,
    );
  }
}
