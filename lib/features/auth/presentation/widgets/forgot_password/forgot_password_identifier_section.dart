import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_event.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_state.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_button.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_decorartion.dart';
import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_label.dart';

Widget forgotPasswordIdentifierSection(
  BuildContext context,
  ForgotPasswordState state,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      forgotPasswordLabel(context, 'Email or Phone Number'),

      SizedBox(height: context.hp(1)),

      TextField(
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        onChanged: (value) {
          context.read<ForgotPasswordBloc>().add(
            ForgotPasswordIdentifierChanged(value),
          );
        },
        decoration: forgotPasswordDecoration(
          context,
          hint: 'Enter email or 10-digit phone',
          errorText: state.identifierError,
        ),
      ),

      SizedBox(height: context.hp(2.5)),

      forgotPasswordButton(
        context,
        text: 'Send OTP',
        loading: state.loading,
        onPressed: () {
          context.read<ForgotPasswordBloc>().add(
            const ForgotPasswordSendOtpPressed(),
          );
        },
      ),
    ],
  );
}
