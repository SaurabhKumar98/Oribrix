import 'package:flutter/widgets.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget buildSuggestionContainer(BuildContext context, {required Widget child}) {
  return Container(
    height: context.hp(30),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(14)),
      border: Border.all(color: context.appTheme.border),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}
