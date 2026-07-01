import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  final Color iconColor;

  final Color backgroundColor;

  final double? size;

  final double? iconSize;

  final EdgeInsetsGeometry? margin;

  const AppBackButton({
    super.key,
    this.onTap,
    this.iconColor = Colors.black,
    this.backgroundColor = Colors.white,
    this.size,
    this.iconSize,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final buttonSize = size ?? context.wp(11);
    final buttonIconSize = iconSize ?? context.sp(18);

    return GestureDetector(
      onTap:
          onTap ??
          () {
            context.pop();
          },

      child: Container(
        width: buttonSize,
        height: buttonSize,

        margin: margin,

        decoration: BoxDecoration(
          color: backgroundColor,

          borderRadius: BorderRadius.circular(buttonSize / 2),

          border: Border.all(color: const Color(0xFFE8E8E8)),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: iconColor,
          size: buttonIconSize,
        ),
      ),
    );
  }
}
