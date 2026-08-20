import 'package:flutter/material.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_state.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_identifier_section.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_otp_section.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_password_dection.dart';

Widget forgotPasswordContent(BuildContext context, ForgotPasswordState state) {
  if (state.otpVerified) {
    return ForgotPasswordPasswordSection(state: state);
  }

  if (state.otpSent) {
    return forgotPasswordOtpSection(context, state);
  }

  return forgotPasswordIdentifierSection(context, state);
}
