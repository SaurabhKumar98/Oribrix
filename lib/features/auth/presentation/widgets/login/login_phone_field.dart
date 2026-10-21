import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/widgets/login/login_field_sheel.dart';

Widget loginPhoneField(
  BuildContext context, {
  Key? key,
  ValueChanged<String>? onChanged,
}) {
  return LoginFieldShell(
    key: key,
    child: Row(
      children: [
        Icon(
          Icons.phone_iphone_rounded,
          size: context.sp(19),
          color: AppColors.icon,
        ),
        SizedBox(width: context.wp(2.5)),
        Text(
          '+91',
          style: TextStyle(
            fontSize: context.sp(14.5),
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(width: context.wp(2.5)),
        Container(width: 1, height: context.hp(2.6), color: AppColors.border),
        SizedBox(width: context.wp(2.5)),
        Expanded(
          child: TextField(
            maxLength: 10,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            cursorColor: AppColors.primary,
            onChanged: (value) {
              context.read<LoginBloc>().add(LoginIdentifierChanged(value));
              onChanged?.call(value);
            },
            style: TextStyle(
              fontSize: context.sp(14.5),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Enter 10-digit mobile number',
              hintStyle: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
                color: AppColors.hintText,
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