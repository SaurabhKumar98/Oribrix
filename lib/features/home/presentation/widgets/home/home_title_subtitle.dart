import 'package:flutter/widgets.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget homeSectionTitlewithSubtitle(
  BuildContext context,
  String title,
  String subTitle, {
  Widget? trailing,
}) {
  final theme = context.appTheme;

  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        width: 4,
        height: context.sp(30),
        decoration: BoxDecoration(
          color: theme.primary,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      SizedBox(width: context.wp(2.5)),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.1)),
            Text(
              subTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(10.5),
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ),
      if (trailing != null) trailing,
    ],
  );
}