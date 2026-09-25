import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';

Widget loginPhoneField(
  BuildContext context, {
  Key? key,
  ValueChanged<String>? onChanged,
}) {
  return Container(
    key: key,
    height: context.hp(6.6),
    padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: const Color(0xFFE2E2E2)),
    ),
    child: Row(
      children: [
        Text(
          '+91',
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.w600,
            color: context.appTheme.textPrimary,
          ),
        ),

        SizedBox(width: context.wp(2.5)),

        Container(
          width: 1,
          height: context.hp(2.5),
          color: const Color(0xFFE2E2E2),
        ),

        SizedBox(width: context.wp(2.5)),

        Expanded(
          child: TextField(
            maxLength: 10,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            cursorColor: AppColors.primary,
            onChanged: (value) {
              context.read<LoginBloc>().add(LoginIdentifierChanged(value));

              onChanged?.call(value);
            },
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w500,
              color: context.appTheme.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Enter mobile number',
              hintStyle: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w400,
                color: context.appTheme.hintText,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    ),
  );
}
