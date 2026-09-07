import 'package:flutter/widgets.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget emptySuggestion(BuildContext context, String text) {
  return Center(
    child: Padding(
      padding: EdgeInsets.all(context.wp(5)),

      child: Text(
        text,

        style: TextStyle(
          color: context.appTheme.textSecondary,

          fontSize: context.sp(13),
        ),
      ),
    ),
  );
}
