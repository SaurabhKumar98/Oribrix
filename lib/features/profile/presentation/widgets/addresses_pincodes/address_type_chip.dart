import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget addressTypeChip(
  BuildContext context, {
  required String title,
  required bool selected,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,

    child: AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      padding: EdgeInsets.symmetric(
        horizontal: context.wp(5),
        vertical: context.hp(1.2),
      ),

      decoration: BoxDecoration(
        color: selected ? context.appTheme.primary : context.appTheme.white,

        borderRadius: BorderRadius.circular(context.radius(30)),

        border: Border.all(
          color: selected ? context.appTheme.primary : context.appTheme.border,
        ),
      ),

      child: Text(
        title,

        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w700,

          color: selected
              ? context.appTheme.white
              : context.appTheme.textSecondary,
        ),
      ),
    ),
  );
}
