import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'home_remote_datasource.dart';

class HomeRemoteDatasourceImpl extends BaseRemoteDatasource
    implements HomeRemoteDatasource {
  final ApiClient apiClient;
  HomeRemoteDatasourceImpl(this.apiClient);

  @override
  Future<HomeResponseModel> getHomeData({
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  }) {
    return apiClient.get(
      url: ApiConstants.home,
      queryParameters: {
        'view': 'initial',
        'limit': limit,
        'rmcLimit': rmcLimit,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      },
      parser: HomeResponseModel.fromJson,
    );
  }

  @override
  Future<HomeResponseModel> getHomeSections() {
    return apiClient.get(
      url: ApiConstants.home,
      parser: HomeResponseModel.fromJson,
    );
  }

  @override
  Future<HomeResponseModel> getHomeFeed({
    required int page,
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  }) {
    return apiClient.get(
      url: ApiConstants.homeFeed,
      queryParameters: {
        'page': page,
        'limit': limit,
        'rmcLimit': rmcLimit,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      },
      parser: HomeResponseModel.fromJson,
    );
  }
}
