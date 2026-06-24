import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/auth/domain/models/login_request_model.dart';
import 'package:housizy/features/auth/domain/models/login_response_model.dart';

import 'auth_remote_datasource.dart';

class AuthRemoteDatasourceImpl
    extends BaseRemoteDatasource
    implements AuthRemoteDatasource {
  final Dio dio;

  AuthRemoteDatasourceImpl(
    this.dio,
  );

  @override
  Future<LoginResponseModel> login({
    required LoginRequestModel request,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );

      final data =
          parseResponse(
        response.data,
      );

      return LoginResponseModel.fromJson(
        data,
      );
    } catch (e) {
      handleError(e);
    }
  }
}