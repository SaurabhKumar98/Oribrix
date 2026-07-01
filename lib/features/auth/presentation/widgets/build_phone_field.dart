import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';

Widget buildPhoneField(BuildContext context) {
  return Container(
    key: const ValueKey('phone'),
    height: context.hp(6.6),
    padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: const Color(0xFFE2E2E2)),
    ),
    child: Row(
      children: [
        Text(
          '+91',
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF8F8F8F),
          ),
        ),

        SizedBox(width: context.wp(3)),

        Container(
          width: 1,
          height: context.hp(2.2),
          color: const Color(0xFFE5E5E5),
        ),

        SizedBox(width: context.wp(3)),

        Expanded(
          child: TextField(
            keyboardType: TextInputType.phone,
            cursorColor: AppColors.primary,
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1D1D1D),
            ),
            decoration: InputDecoration(
              hintText: 'Enter Mobile Number',
              hintStyle: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w500,
                color: AppColors.hintText,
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
              context.read<LoginBloc>().add(LoginPhoneChanged(value));
            },
          ),
        ),
      ],
    ),
  );
}
