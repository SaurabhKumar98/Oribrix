import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';

Widget buildEmailField(
  BuildContext context, {
  Key? key,
  bool showSendOtp = false,
}) {
  return Container(
    key: key,
    height: context.hp(6.6),
    padding: EdgeInsets.only(left: context.wp(5), right: context.wp(2)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: const Color(0xFFE2E2E2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.email_outlined, color: Color(0xFFA0A0A0)),

        SizedBox(width: context.wp(2.5)),

        Expanded(
          child: TextField(
            keyboardType: TextInputType.emailAddress,
            cursorColor: AppColors.primary,
            decoration: const InputDecoration(
              hintText: "Enter email address",
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            onChanged: (value) {
              context.read<LoginBloc>().add(LoginIdentifierChanged(value));
            },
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
