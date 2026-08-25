import 'dart:io';
import 'package:housizy/core/shared/models/general_model.dart';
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
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;

  AuthRepositoryImpl(this.remoteDatasource);

  @override
  Future<LoginResponseModel> loginWithPassword({
    required LoginWithPasswordRequestModel request,
  }) async {
    return await remoteDatasource.loginWithPassword(request: request);
  }

  @override
  Future<SendLoginOtpResponseModel> sendLoginOtp({
    required SendLoginOtpRequestModel request,
  }) async {
    return await remoteDatasource.sendLoginOtp(request: request);
  }

  @override
  Future<LoginResponseModel> loginWithOtp({
    required LoginWithOtpRequestModel request,
  }) async {
    return await remoteDatasource.loginWithOtp(request: request);
  }

  @override
  Future<SignupResponseModel> signup({
    required File profileImage,
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String pincode,
    String? referralCode,
  }) async {
    return await remoteDatasource.signup(
      request: SignupRequestModel(
        profileImage: profileImage,
        fullName: fullName,
        phone: phone,
        email: email,
        password: password,
        pincode: pincode,
        referralCode: referralCode,
      ),
    );
  }

  @override
  Future<VerifyOtpResponseModel> verifyOtp({
    required String identifier,
    required String otp,
    required String fcmToken,
  }) async {
    return remoteDatasource.verifyOtp(
      request: VerifyOtpRequestModel(
        identifier: identifier,
        otp: otp,
        fcmToken: fcmToken,
      ),
    );
  }

  @override
  Future<GeneralModel> resendOTP({required String identifier}) {
    return remoteDatasource.resendOTP(identifier: identifier);
  }

  @override
  Future<GeneralModel> sendForgotPasswordOtp({required String identifier}) {
    return remoteDatasource.sendForgotPasswordOtp(identifier: identifier);
  }

  @override
  Future<ForgotPasswordOTPResponseModel> verifyForgotPasswordOtp({
    required String identifier,
    required String otp,
  }) {
    return remoteDatasource.verifyForgotPasswordOtp(
      identifier: identifier,
      otp: otp,
    );
  }

  @override
  Future<GeneralModel> updateNewPassword({required dynamic body}) {
    return remoteDatasource.updateNewPassword(body: body);
  }
}
