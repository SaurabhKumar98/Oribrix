import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class AppToast {
  static void success(BuildContext context, String message) {
    _show(context, message, const Color(0xFF16A34A), Icons.check_rounded);
  }

  static void error(BuildContext context, String message) {
    _show(context, message, const Color(0xFFDC2626), Icons.error);
  }

  static void warning(BuildContext context, String message) {
    _show(
      context,
      message,
      const Color(0xFFF59E0B),
      Icons.warning_amber_rounded,
    );
  }

  static void info(BuildContext context, String message) {
    _show(
      context,
      message,
      const Color(0xFF2563EB),
      Icons.info_outline_rounded,
    );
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

    showTopSnackBar(
      Overlay.of(context),

      Material(
        color: Colors.transparent,

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: context.wp(82)),

              margin: EdgeInsets.only(top: context.hp(1.5)),

              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.6),
              ),

              decoration: BoxDecoration(
                color: color,

                borderRadius: BorderRadius.circular(context.radius(18)),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),

                    blurRadius: context.radius(14),

                    offset: Offset(0, context.hp(0.5)),
                  ),
                ],
              ),

              child: Row(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Container(
                    padding: EdgeInsets.all(context.spacing(5)),

                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),

                      shape: BoxShape.circle,
                    ),

                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: context.sp(16),
                    ),
                  ),

                  SizedBox(width: context.wp(1)),

                  Flexible(
                    child: Text(
                      message,

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white,

                        fontSize: context.sp(14),

                        fontWeight: FontWeight.w600,

                        height: 1.4,

                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      displayDuration: const Duration(seconds: 3),

      animationDuration: const Duration(milliseconds: 300),
    );
  }
}
