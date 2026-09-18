import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_event.dart';

Widget signUpPhoneField(BuildContext context, {String? errorText}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        keyboardType: TextInputType.phone,
        maxLength: 10,
        onChanged: (value) {
          context.read<SignupBloc>().add(SignupPhoneChanged(value));
        },
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.w600,
          color: context.appTheme.textPrimary,
        ),
        decoration: InputDecoration(
          prefixText: '+91 ',
          prefixStyle: TextStyle(
            fontSize: context.sp(14),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
          hintText: 'Enter mobile number',
          hintStyle: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
          counterText: '',
          filled: true,
          fillColor: context.appTheme.background,
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.8),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(14)),
            borderSide: BorderSide(color: context.appTheme.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(14)),
            borderSide: BorderSide(
              color: errorText != null
                  ? Colors.red.shade400
                  : context.appTheme.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(14)),
            borderSide: BorderSide(
              color: errorText != null
                  ? Colors.red.shade500
                  : context.appTheme.primary,
              width: 1.5,
            ),
          ),
        ),
      ),

      if (errorText != null && errorText.isNotEmpty) ...[
        SizedBox(height: context.hp(0.6)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(15),
              color: Colors.red.shade600,
            ),
            SizedBox(width: context.wp(1.2)),
            Expanded(
              child: Text(
                errorText,
                style: TextStyle(
                  fontSize: context.sp(11.5),
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade600,
                ),
              ),
            ),
          ],
        ),
      ],
    ],
  );
}
