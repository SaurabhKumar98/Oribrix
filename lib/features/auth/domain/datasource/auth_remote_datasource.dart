import 'package:housizy/features/auth/domain/models/login/login_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_response_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/otp/verify_otp_response_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_request_model.dart';
import 'package:housizy/features/auth/domain/models/signup/signup_response_model.dart';

abstract class AuthRemoteDatasource {
  Future<LoginResponseModel> login({required LoginRequestModel request});

  Future<SignupResponseModel> signup({required SignupRequestModel request});

  Future<VerifyOtpResponseModel> verifyOtp({
    required VerifyOtpRequestModel request,
  });
}
