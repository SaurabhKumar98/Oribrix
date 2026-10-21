import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';
import 'package:housizy/features/auth/presentation/widgets/login/login_field_sheel.dart';

Widget loginEmailField(
  BuildContext context, {
  Key? key,
  bool showSendOtp = false,
}) {
  return LoginFieldShell(
    key: key,
    child: Row(
      children: [
        Icon(
          Icons.mail_outline_rounded,
          size: context.sp(19),
          color: AppColors.icon,
        ),
        SizedBox(width: context.wp(2.5)),
        Expanded(
          child: Material(
            color: Colors.transparent,
            child: TextField(
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              cursorColor: AppColors.primary,
              style: TextStyle(
                fontSize: context.sp(14.5),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'name@example.com',
                hintStyle: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w400,
                  color: AppColors.hintText,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isDense: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                context.read<LoginBloc>().add(LoginIdentifierChanged(value));
              },
            ),
          ),
        ),
        if (showSendOtp)
          BlocBuilder<LoginBloc, LoginState>(
            buildWhen: (p, c) => p.isLoading != c.isLoading,
            builder: (context, state) {
              return GestureDetector(
                onTap: state.isLoading
                    ? null
                    : () {
                        context.read<LoginBloc>().add(
                          const LoginWithOtpSubmitted(),
                        );
                      },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(.8),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(context.radius(10)),
                  ),
                  child: state.isLoading
                      ? SizedBox(
                          width: context.sp(16),
                          height: context.sp(16),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text(
                          'Send OTP',
                          style: TextStyle(
                            color: AppColors.white,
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