import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget gstTextField(
  BuildContext context, {
  required TextEditingController controller,
  required String hint,
  int maxLines = 1,
  String? errorText,
  TextCapitalization textCapitalization = TextCapitalization.words,
}) {
  final hasError = errorText != null && errorText.trim().isNotEmpty;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        textCapitalization: textCapitalization,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: context.sp(12),
            fontWeight: FontWeight.w500,
            color: context.appTheme.textSecondary,
          ),
          filled: true,
          fillColor: context.appTheme.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(15)),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(15)),
            borderSide: BorderSide(
              color: hasError
                  ? context.appTheme.error
                  : context.appTheme.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(15)),
            borderSide: BorderSide(
              color: hasError
                  ? context.appTheme.error
                  : context.appTheme.primary,
            ),
          ),
        ),
      ),
      if (hasError) ...[
        SizedBox(height: context.hp(0.7)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
          child: Text(
            errorText,
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w500,
              color: context.appTheme.error,
            ),
          ),
        ),
      ],
    ],
  );
}
