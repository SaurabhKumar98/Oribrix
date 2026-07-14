import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';

class DiscoverRemoteDatasourceImpl extends BaseRemoteDatasource
    implements DiscoverRemoteDatasource {
  final ApiClient dio;

  DiscoverRemoteDatasourceImpl(this.dio);

  @override
  Future<DiscoverResponseModel> getDiscoverData({
    String? name,
    int page = 1,
    int limit = 10,
  }) async {
    return dio.get(
      url: ApiConstants.discover,
      parser: DiscoverResponseModel.fromJson,
      queryParameters: {
        if (name != null && name.isNotEmpty) 'name': name,
        'page': page,
        'limit': limit,
      },
    );
  }
}
