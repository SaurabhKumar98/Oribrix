import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource.dart';
import 'package:housizy/features/auth/domain/models/login/login_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_response_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_request_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_response_model.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;

  AuthRepositoryImpl(this.remoteDatasource);

  @override
  Future<Result<LoginResponseModel>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await remoteDatasource.login(
        request: LoginRequestModel(phone: phone, password: password),
      );

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (_) {
      return Result.failure('Something went wrong. Please try again.');
    }
  }

  @override
  Future<Result<SignupResponseModel>> signup({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String pincode,
  }) async {
    try {
      final response = await remoteDatasource.signup(
        request: SignupRequestModel(
          fullName: fullName,
          phone: phone,
          email: email,
          password: password,
          pincode: pincode,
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
    required String phone,
    required String otp,
  }) async {
    try {
      final response = await remoteDatasource.verifyOtp(
        request: VerifyOtpRequestModel(phone: phone, otp: otp),
      );

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }
}
