import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget buildEmailField(BuildContext context) {
  return Container(
    key: const ValueKey('email'),
    height: context.hp(6.6),
    padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: const Color(0xFFE2E2E2)),
    ),
    child: Row(
      children: [
        Icon(
          Icons.email_outlined,
          size: context.sp(20),
          color: const Color(0xFF9B9B9B),
        ),

        SizedBox(width: context.wp(3)),

        Expanded(
          child: TextField(
            keyboardType: TextInputType.emailAddress,
            cursorColor: AppColors.primary,
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1D1D1D),
            ),
            decoration: InputDecoration(
              hintText: 'Enter your email',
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
          ),
        ),
      ],
    ),
  );
}
