import 'package:housizy/core/shared/models/general_model.dart';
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

abstract class AuthRemoteDatasource {
  Future<LoginResponseModel> loginWithPassword({
    required LoginWithPasswordRequestModel request,
  });

  Future<SendLoginOtpResponseModel> sendLoginOtp({
    required SendLoginOtpRequestModel request,
  });

  Future<LoginResponseModel> loginWithOtp({
    required LoginWithOtpRequestModel request,
  });

  Future<SignupResponseModel> signup({required SignupRequestModel request});

  Future<VerifyOtpResponseModel> verifyOtp({
    required VerifyOtpRequestModel request,
  });

  Future<GeneralModel> resendOTP({required String identifier});

  Future<GeneralModel> sendForgotPasswordOtp({required String identifier});

  Future<ForgotPasswordOTPResponseModel> verifyForgotPasswordOtp({
    required String identifier,
    required String otp,
  });

  Future<GeneralModel> updateNewPassword({required dynamic body});
}
