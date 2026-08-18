import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget gstTextField(
  BuildContext context, {
  required TextEditingController controller,
  required String label,
  required String hint,
  int maxLines = 1,
  String? Function(String?)? validator,
  TextCapitalization textCapitalization = TextCapitalization.words,
}) {
  return TextFormField(
    controller: controller,
    maxLines: maxLines,
    textCapitalization: textCapitalization,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontWeight: FontWeight.w400,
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
        borderSide: BorderSide(color: context.appTheme.border),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(15)),
        borderSide: BorderSide(color: context.appTheme.primary),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(15)),
        borderSide: BorderSide(color: context.appTheme.error),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(15)),
        borderSide: BorderSide.none,
      ),
    ),
    validator: validator,
  );
}
