import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/search/domain/datasource/search_remote_datasource.dart';
import 'package:housizy/features/search/domain/models/search_response_model.dart';

class SearchRemoteDatasourceImpl implements SearchRemoteDatasource {
  final ApiClient apiClient;

  SearchRemoteDatasourceImpl(this.apiClient);

  @override
  Future<SearchResponseModel> getSearchProducts({required String searchQuery}) {
    return apiClient.get(
      url: ApiConstants.searchProducts,
      queryParameters: {'q': searchQuery},
      parser: SearchResponseModel.fromJson,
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
