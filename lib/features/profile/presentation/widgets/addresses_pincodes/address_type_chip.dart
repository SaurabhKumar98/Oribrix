import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

IconData _defaultIconFor(String title) {
  switch (title.toLowerCase()) {
    case 'home':
      return Icons.home_outlined;
    case 'work':
      return Icons.work_outline_rounded;
    default:
      return Icons.place_outlined;
  }
}

/// Same parameters as before. The icon is picked from the title automatically
/// (Home / Work / Other) and can be overridden with [icon].
///
/// Works inside a plain Row, or wrapped in Expanded to fill the width.
Widget addressTypeChip(
  BuildContext context, {
  required String title,
  required bool selected,
  required VoidCallback onTap,
  IconData? icon,
}) {
  final theme = context.appTheme;

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(context.radius(14)),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.3),
      ),
      decoration: BoxDecoration(
        color: selected ? theme.primary.withValues(alpha: 0.08) : theme.white,
        borderRadius: BorderRadius.circular(context.radius(14)),
        border: Border.all(
          color: selected ? theme.primary : theme.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon ?? _defaultIconFor(title),
            size: context.sp(18),
            color: selected ? theme.primary : theme.textSecondary,
          ),
          SizedBox(width: context.wp(1.8)),
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w700,
              color: selected ? theme.primary : theme.textPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}