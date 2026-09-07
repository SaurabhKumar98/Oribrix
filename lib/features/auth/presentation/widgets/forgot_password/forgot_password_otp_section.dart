import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_event.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_state.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_button.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_label.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_otp_send_indicator.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_pintheme.dart';
import 'package:pinput/pinput.dart';

Widget forgotPasswordOtpSection(
  BuildContext context,
  ForgotPasswordState state,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      forgotPasswordOtpSentIndicator(context, state.identifier),

      SizedBox(height: context.hp(2)),

      forgotPasswordLabel(context, 'Enter OTP'),

      SizedBox(height: context.hp(1)),

      Pinput(
        length: 6,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          context.read<ForgotPasswordBloc>().add(
            ForgotPasswordOtpChanged(value),
          );
        },
        defaultPinTheme: forgotPasswordpinTheme(context),
        focusedPinTheme: forgotPasswordpinTheme(context, focused: true),
        submittedPinTheme: forgotPasswordpinTheme(context, submitted: true),
        errorPinTheme: forgotPasswordpinTheme(context, error: true),
        errorText: state.otpError,
        forceErrorState: state.otpError != null,
        pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
      ),

      SizedBox(height: context.hp(3)),

      forgotPasswordButton(
        context,
        text: 'Verify OTP',
        loading: state.loading,
        onPressed: () {
          context.read<ForgotPasswordBloc>().add(
            const ForgotPasswordVerifyOtpPressed(),
          );
        },
      ),
    ],
  );
}
