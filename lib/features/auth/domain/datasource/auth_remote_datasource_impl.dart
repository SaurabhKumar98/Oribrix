import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource.dart';
import 'package:housizy/features/auth/domain/models/login/login_response_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_with_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_with_password_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/send_login_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/send_login_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_request_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_response_model.dart';

class AuthRemoteDatasourceImpl extends BaseRemoteDatasource
    implements AuthRemoteDatasource {
  final ApiClient apiClient;

  AuthRemoteDatasourceImpl(this.apiClient);

  @override
  Future<LoginResponseModel> loginWithPassword({
    required LoginWithPasswordRequestModel request,
  }) async {
    return apiClient.post(
      url: ApiConstants.login,
      data: request.toJson(),
      parser: LoginResponseModel.fromJson,
    );
  }

  @override
  Future<SendLoginOtpResponseModel> sendLoginOtp({
    required SendLoginOtpRequestModel request,
  }) async {
    return apiClient.post(
      url: ApiConstants.sendOTP,
      data: request.toJson(),
      parser: SendLoginOtpResponseModel.fromJson,
    );
  }

  @override
  Future<LoginResponseModel> loginWithOtp({
    required LoginWithOtpRequestModel request,
  }) async {
    return apiClient.post(
      url: ApiConstants.login,
      data: request.toJson(),
      parser: LoginResponseModel.fromJson,
    );
  }

  @override
  Future<SignupResponseModel> signup({
    required SignupRequestModel request,
  }) async {
    return apiClient.post(
      url: ApiConstants.signup,
      data: request.toJson(),
      parser: SignupResponseModel.fromJson,
    );
  }

  @override
  Future<VerifyOtpResponseModel> verifyOtp({
    required VerifyOtpRequestModel request,
  }) async {
    return apiClient.post(
      url: ApiConstants.verifyOtp,
      data: request.toJson(),
      parser: VerifyOtpResponseModel.fromJson,
    );
  }
}
