import 'dart:io';

import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/auth/domain/models/login/login_response_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_with_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_with_password_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/send_login_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/send_login_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_response_model.dart';

abstract class AuthRepository {
  Future<Result<LoginResponseModel>> loginWithPassword({
    required LoginWithPasswordRequestModel request,
  });

  Future<Result<SendLoginOtpResponseModel>> sendLoginOtp({
    required SendLoginOtpRequestModel request,
  });

  Future<Result<LoginResponseModel>> loginWithOtp({
    required LoginWithOtpRequestModel request,
  });

  Future<Result<SignupResponseModel>> signup({
    required File profileImage,
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String pincode,
    String? referralCode,
  });

  Future<Result<VerifyOtpResponseModel>> verifyOtp({
    required String identifier,
    required String otp,
  });
}
