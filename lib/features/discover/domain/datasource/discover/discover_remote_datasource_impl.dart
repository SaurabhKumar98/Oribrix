import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';

class DiscoverRemoteDatasourceImpl extends BaseRemoteDatasource
    implements DiscoverRemoteDatasource {
  final Dio dio;

  DiscoverRemoteDatasourceImpl(this.dio);

  @override
  Future<DiscoverResponseModel> getDiscoverData() async {
    try {
      final response = await dio.get(ApiConstants.discover);

      final data = parseResponse(response.data);

      return DiscoverResponseModel.fromJson(data);
    } catch (e) {
      handleError(e);
    }
  }
}
