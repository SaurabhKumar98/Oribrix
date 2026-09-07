import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_event.dart';

Widget signUpPhoneField(BuildContext context) {
  return Container(
    height: context.hp(6.6),
    padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Row(
      children: [
        Text(
          '+91',
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.w600,
            color: context.appTheme.textSecondary,
          ),
        ),

        SizedBox(width: context.wp(3)),

        Container(
          width: 1,
          height: context.hp(2.4),
          color: context.appTheme.textSecondary,
        ),

        SizedBox(width: context.wp(3)),

        Expanded(
          child: TextField(
            maxLength: 10,
            keyboardType: TextInputType.phone,
            cursorColor: context.appTheme.primary,
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              counterText: "",
              hintText: 'Enter Mobile Number',
              hintStyle: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w500,
                color: context.appTheme.hintText,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (value) {
              context.read<SignupBloc>().add(SignupPhoneChanged(value));
            },
          ),
        ),
      ],
    ),
  );
}
