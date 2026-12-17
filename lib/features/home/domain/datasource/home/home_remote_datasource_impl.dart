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
  Future<HomeResponseModel> getHomeData({int rmcPage = 1, int rmcLimit = 10}) {
    return apiClient.get(
      url: ApiConstants.home,
      queryParameters: {'rmcPage': rmcPage, 'rmcLimit': rmcLimit},
      parser: HomeResponseModel.fromJson,
    );
  }
}