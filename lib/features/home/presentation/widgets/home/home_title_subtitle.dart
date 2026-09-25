import 'package:flutter/widgets.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget homeSectionTitlewithSubtitle(
  BuildContext context,
  String title,
  String subTitle,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(15.5),
          fontWeight: FontWeight.bold,
          color: context.appTheme.textPrimary,
        ),
      ),

      Text(
        subTitle,
        style: TextStyle(
          fontSize: context.sp(10),
          fontWeight: FontWeight.w500,
          color: context.appTheme.textSecondary.withValues(alpha: 0.7),
        ),
      ),
    ],
  );
}
