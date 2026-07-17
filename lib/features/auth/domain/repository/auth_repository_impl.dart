import 'dart:io';
import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/errors/result.dart';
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
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;

  AuthRepositoryImpl(this.remoteDatasource);

  @override
  Future<Result<LoginResponseModel>> loginWithPassword({
    required LoginWithPasswordRequestModel request,
  }) async {
    try {
      final response = await remoteDatasource.loginWithPassword(
        request: request,
      );

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  @override
  Future<Result<SendLoginOtpResponseModel>> sendLoginOtp({
    required SendLoginOtpRequestModel request,
  }) async {
    try {
      final response = await remoteDatasource.sendLoginOtp(request: request);

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  @override
  Future<Result<LoginResponseModel>> loginWithOtp({
    required LoginWithOtpRequestModel request,
  }) async {
    try {
      final response = await remoteDatasource.loginWithOtp(request: request);

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  @override
  Future<Result<SignupResponseModel>> signup({
    required File profileImage,
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String pincode,
    String? referralCode,
  }) async {
    try {
      final response = await remoteDatasource.signup(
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

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  @override
  Future<Result<VerifyOtpResponseModel>> verifyOtp({
    required String identifier,
    required String otp,
  }) async {
    try {
      final response = await remoteDatasource.verifyOtp(
        request: VerifyOtpRequestModel(identifier: identifier, otp: otp),
      );

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }
}
