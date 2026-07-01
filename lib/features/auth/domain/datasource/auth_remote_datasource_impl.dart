import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource.dart';
import 'package:housizy/features/auth/domain/models/login/login_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_response_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_request_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_response_model.dart';

class AuthRemoteDatasourceImpl extends BaseRemoteDatasource
    implements AuthRemoteDatasource {
  final Dio dio;

  AuthRemoteDatasourceImpl(this.dio);

  @override
  Future<LoginResponseModel> login({required LoginRequestModel request}) async {
    try {
      final response = await dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );

      final data = parseResponse(response.data);

      return LoginResponseModel.fromJson(data);
    } catch (e) {
      handleError(e);
    }
  }

  @override
  Future<SignupResponseModel> signup({
    required SignupRequestModel request,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.signup,
        data: request.toJson(),
      );

      final data = parseResponse(response.data);

      return SignupResponseModel.fromJson(data);
    } catch (e) {
      handleError(e);
    }
  }

  @override
  Future<VerifyOtpResponseModel> verifyOtp({
    required VerifyOtpRequestModel request,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.verifyOtp,
        data: request.toJson(),
      );

      final data = parseResponse(response.data);

      return VerifyOtpResponseModel.fromJson(data);
    } catch (e) {
      handleError(e);
    }
  }
}
