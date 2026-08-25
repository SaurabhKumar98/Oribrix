import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';

Widget loginPhoneField(
  BuildContext context, {
  Key? key,
  bool showSendOtp = false,
}) {
  return Container(
    key: key,
    height: context.hp(6.6),
    padding: EdgeInsets.only(left: context.wp(5), right: context.wp(2)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: const Color(0xFFE2E2E2)),
    ),
    child: Row(
      children: [
        Text("+91", style: TextStyle(fontWeight: FontWeight.w600)),

        SizedBox(width: context.wp(2)),

        Expanded(
          child: Material(
            color: Colors.transparent,
            child: TextField(
              maxLength: 10,
              keyboardType: TextInputType.phone,
              cursorColor: AppColors.primary,

              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textPrimary,
              ),

              decoration: InputDecoration(
                counterText: "",
                hintText: "Enter mobile number",
                hintStyle: TextStyle(color: context.appTheme.hintText),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
              onChanged: (value) {
                context.read<LoginBloc>().add(LoginIdentifierChanged(value));
              },
            ),
          ),
        ),

        if (showSendOtp)
          BlocBuilder<LoginBloc, LoginState>(
            buildWhen: (previous, current) =>
                previous.isLoading != current.isLoading,
            builder: (context, state) {
              return GestureDetector(
                onTap: state.isLoading
                    ? null
                    : () {
                        context.read<LoginBloc>().add(
                          const LoginWithOtpSubmitted(),
                        );
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(.8),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(context.radius(20)),
                  ),
                  child: state.isLoading
                      ? SizedBox(
                          width: context.sp(16),
                          height: context.sp(16),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          "Send OTP",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: context.sp(12),
                          ),
                        ),
                ),
              );
            },
          ),
      ],
    ),
  );
}
