import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_event.dart';
import 'package:housizy/features/auth/presentation/widgets/signup/signup_textfield.dart';

Widget signUpPhoneField(
  BuildContext context, {
  String? label,
  bool isRequired = false,
  String? errorText,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) signUpFieldLabel(context, label, isRequired: isRequired),

      TextField(
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        maxLength: 10,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        cursorColor: AppColors.primary,
        onChanged: (value) {
          context.read<SignupBloc>().add(SignupPhoneChanged(value));
        },
        style: TextStyle(
          fontSize: context.sp(14.5),
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: AppColors.textPrimary,
        ),
        decoration: signUpInputDecoration(
          context,
          hint: 'Enter 10-digit mobile number',
          errorText: errorText,
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: context.wp(4), right: context.wp(3)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '+91',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(width: context.wp(3)),
                Container(
                  width: 1,
                  height: context.sp(20),
                  color: AppColors.border,
                ),
              ],
            ),
          ),
        ),
      ),

      signUpFieldError(context, errorText),
    ],
  );
}