import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/auth/domain/models/login/login_response_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_response_model.dart';

abstract class AuthRepository {
  Future<Result<LoginResponseModel>> login({
    required String phone,
    required String password,
  });

  Future<Result<SignupResponseModel>> signup({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String pincode,
  });

  Future<Result<VerifyOtpResponseModel>> verifyOtp({
    required String phone,
    required String otp,
  });
}
