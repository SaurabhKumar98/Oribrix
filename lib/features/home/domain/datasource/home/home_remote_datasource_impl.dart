import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'home_remote_datasource.dart';

class HomeRemoteDatasourceImpl extends BaseRemoteDatasource
    implements HomeRemoteDatasource {
  final Dio dio;

  HomeRemoteDatasourceImpl(this.dio);

  @override
  Future<HomeResponseModel> getHomeData() async {
    try {
      final response = await dio.get(ApiConstants.home);

      final data = parseResponse(response.data);

      return HomeResponseModel.fromJson(data);
    } catch (e) {
      handleError(e);
    }
  }
}