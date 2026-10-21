import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

/// Shared text field used by the Add Address screen and the Edit Address sheet.
///
/// Same parameters as before, plus an optional [controller] so the edit sheet
/// can reuse it too.
Widget addressInputField(
  BuildContext context, {
  required String title,
  required String hint,
  int maxLines = 1,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  String? errorText,
  bool requiredField = false,
  TextEditingController? controller,
  TextCapitalization textCapitalization = TextCapitalization.sentences,
  required Function(String value) onChanged,
}) {
  final theme = context.appTheme;
  final hasError = errorText != null && errorText.trim().isNotEmpty;

  OutlineInputBorder border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
          if (requiredField)
            Padding(
              padding: EdgeInsets.only(left: context.wp(0.8)),
              child: Text(
                '*',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: theme.error,
                ),
              ),
            ),
        ],
      ),

      SizedBox(height: context.hp(0.9)),

      TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textCapitalization: textCapitalization,
        maxLines: maxLines,
        onChanged: onChanged,
        cursorColor: theme.primary,
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.w600,
          color: theme.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w500,
            color: theme.textSecondary.withValues(alpha: 0.8),
          ),
          filled: true,
          fillColor: theme.background,
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.7),
          ),
          border: border(hasError ? theme.error : theme.border),
          enabledBorder: border(hasError ? theme.error : theme.border),
          focusedBorder: border(
            hasError ? theme.error : theme.primary,
            width: 1.5,
          ),
        ),
      ),

      if (hasError) ...[
        SizedBox(height: context.hp(0.6)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: context.hp(0.1)),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: context.sp(13),
                  color: theme.error,
                ),
              ),
              SizedBox(width: context.wp(1.2)),
              Expanded(
                child: Text(
                  errorText,
                  style: TextStyle(
                    fontSize: context.sp(11),
                    fontWeight: FontWeight.w500,
                    color: theme.error,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}