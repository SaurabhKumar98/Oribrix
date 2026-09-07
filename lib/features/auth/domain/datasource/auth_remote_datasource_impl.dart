import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource.dart';
import 'package:housizy/features/auth/domain/models/forgot_password/forgot_password_otp_response_model.dart';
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
    final formData = FormData.fromMap({
      'fullName': request.fullName,
      'mobile': request.phone,
      'email': request.email,
      'password': request.password,
      'pincode': request.pincode,

      if (request.referralCode != null && request.referralCode!.isNotEmpty)
        'referralCode': request.referralCode,

      if (request.profileImage != null)
        'photo': await MultipartFile.fromFile(
          request.profileImage!.path,
          filename: request.profileImage!.path.split('/').last,
        ),
    });

    return apiClient.post(
      url: ApiConstants.signup,
      data: formData,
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

  @override
  Future<GeneralModel> resendOTP({required String identifier}) {
    return apiClient.post(
      url: ApiConstants.resendOTP,
      data: {'identifier': identifier},
      parser: GeneralModel.fromJson,
    );
  }

  @override
  Future<GeneralModel> sendForgotPasswordOtp({required String identifier}) {
    return apiClient.post(
      url: ApiConstants.forgotPasswordSendOtp,
      data: {"identifier": identifier},
      parser: GeneralModel.fromJson,
    );
  }

  @override
  Future<ForgotPasswordOTPResponseModel> verifyForgotPasswordOtp({
    required String identifier,
    required String otp,
  }) {
    return apiClient.post(
      url: ApiConstants.forgotPasswordVerifyOtp,
      data: {"identifier": identifier, "otp": otp},
      parser: ForgotPasswordOTPResponseModel.fromJson,
    );
  }

  @override
  Future<GeneralModel> updateNewPassword({required dynamic body}) {
    return apiClient.patch(
      url: ApiConstants.updatePassword,
      data: body,
      parser: GeneralModel.fromJson,
    );
  }
}
