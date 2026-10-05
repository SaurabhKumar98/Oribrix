import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class AppToast {
  static void success(BuildContext context, String message) {
    _show(
      context,
      message,
      context.appTheme.success,
      Icons.check_circle_rounded,
    );
  }

  static void error(BuildContext context, String message) {
    _show(context, message, context.appTheme.error, Icons.error_rounded);
  }

  static void warning(BuildContext context, String message) {
    _show(context, message, context.appTheme.warning, Icons.warning_rounded);
  }

  static void info(BuildContext context, String message) {
    _show(context, message, context.appTheme.primary, Icons.info_rounded);
  }

  static void _show(
    BuildContext context,
    String message,
    Color color,
    IconData icon,
  ) {
    if (message.trim().isEmpty) {
      return;
    }

    final radius = context.radius(16);

    showTopSnackBar(
      Overlay.of(context),
      Material(
        color: Colors.transparent,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: context.wp(88)),
              margin: EdgeInsets.only(
                top: context.hp(1.2),
                left: context.wp(4),
                right: context.wp(4),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3.5),
                vertical: context.hp(1.1),
              ),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                  width: 0.7,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: context.radius(16),
                    spreadRadius: 0,
                    offset: Offset(0, context.hp(0.7)),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: context.radius(10),
                    offset: Offset(0, context.hp(0.3)),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: context.wp(9.5),
                    height: context.wp(9.5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: context.sp(17),
                    ),
                  ),
                  SizedBox(width: context.wp(2.5)),
                  Flexible(
                    child: Text(
                      message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.sp(12.5),
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        letterSpacing: 0.05,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      displayDuration: const Duration(seconds: 2),
      animationDuration: const Duration(milliseconds: 280),
      dismissType: DismissType.onSwipe,
    );
  }
}
