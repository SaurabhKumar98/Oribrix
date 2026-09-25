import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;

    switch (status.toUpperCase()) {
      case "DELIVERED":
        bg = context.appTheme.success.withValues(alpha: 0.15);
        text = context.appTheme.success;
        break;

      case "SHIPPED":
      case "ACTIVE":
      case "PLACED":
        bg = context.appTheme.warning.withValues(alpha: 0.15);
        text = context.appTheme.warning;
        break;

      case "CANCELLED":
        bg = context.appTheme.error.withValues(alpha: 0.15);
        text = context.appTheme.error;
        break;

      default:
        bg = context.appTheme.black.withValues(alpha: 0.15);
        text = context.appTheme.black;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(.5),
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(context.radius(10)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: text,
          fontSize: context.sp(10),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
