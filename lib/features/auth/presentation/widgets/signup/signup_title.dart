import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

const _fieldFill = Color(0xFFFAFBFC);
const _fieldBorder = Color(0xFFE1E5EC);

InputDecoration signUpInputDecoration(
  BuildContext context, {
  required String hint,
  String? errorText,
  Widget? prefixIcon,
  BoxConstraints? prefixIconConstraints,
}) {
  final theme = context.appTheme;
  final hasError = errorText != null && errorText.isNotEmpty;

  OutlineInputBorder border(Color color, [double width = 1.2]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontSize: context.sp(14),
      fontWeight: FontWeight.w400,
      color: const Color(0xFF9AA0AB),
    ),
    counterText: '',
    isDense: true,
    filled: true,
    fillColor: hasError ? Colors.red.shade50 : _fieldFill,
    prefixIcon: prefixIcon,
    prefixIconConstraints: prefixIconConstraints,
    contentPadding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(1.7),
    ),
    border: border(_fieldBorder),
    enabledBorder: border(hasError ? Colors.red.shade300 : _fieldBorder),
    focusedBorder: border(
      hasError ? Colors.red.shade500 : theme.primary,
      1.6,
    ),
  );
}

Widget signUpFieldLabel(
  BuildContext context,
  String text, {
  bool isRequired = false,
}) {
  return Padding(
    padding: EdgeInsets.only(bottom: context.hp(1)),
    child: Text.rich(
      TextSpan(
        text: text,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w600,
          color: context.appTheme.textPrimary,
        ),
        children: [
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red.shade600),
            ),
        ],
      ),
    ),
  );
}

Widget signUpFieldError(BuildContext context, String? errorText) {
  if (errorText == null || errorText.isEmpty) return const SizedBox.shrink();

  return Padding(
    padding: EdgeInsets.only(top: context.hp(0.8)),
    child: Row(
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
              fontSize: context.sp(12),
              fontWeight: FontWeight.w500,
              height: 1.3,
              color: Colors.red.shade600,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget signUpTextField(
  BuildContext context, {
  required String hint,
  required ValueChanged<String> onChanged,
  String? label,
  bool isRequired = false,
  IconData? icon,
  TextInputType? keyboardType,
  TextInputAction textInputAction = TextInputAction.next,
  TextCapitalization textCapitalization = TextCapitalization.none,
  bool isPincode = false,
  String? errorText,
}) {
  final theme = context.appTheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) signUpFieldLabel(context, label, isRequired: isRequired),
      TextField(
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        maxLength: isPincode ? 6 : null,
        inputFormatters:
            isPincode ? [FilteringTextInputFormatter.digitsOnly] : null,
        cursorColor: theme.primary,
        onChanged: onChanged,
        style: TextStyle(
          fontSize: context.sp(14.5),
          fontWeight: FontWeight.w600,
          color: theme.textPrimary,
        ),
        decoration: signUpInputDecoration(
          context,
          hint: hint,
          errorText: errorText,
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          prefixIcon: icon == null
              ? null
              : Padding(
                  padding: EdgeInsets.only(
                    left: context.wp(4),
                    right: context.wp(2.5),
                  ),
                  child: Icon(
                    icon,
                    size: context.sp(19),
                    color: theme.primary,
                  ),
                ),
        ),
      ),
      signUpFieldError(context, errorText),
    ],
  );
}