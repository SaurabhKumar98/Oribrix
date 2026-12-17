import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';

class RmcStatusChip extends StatelessWidget {
  final String status;

  const RmcStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final normalized = status.trim().toUpperCase();
    final Color background;
    final Color foreground;
    switch (normalized) {
      case 'SUCCESS':
        background = theme.success.withValues(alpha: 0.12);
        foreground = theme.success;
      case 'IN_PROGRESS':
        background = theme.primary.withValues(alpha: 0.12);
        foreground = theme.primary;
      default:
        background = theme.warning.withValues(alpha: 0.16);
        foreground = theme.warning;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.6),
        vertical: context.hp(0.45),
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(context.radius(20)),
      ),
      child: Text(
        rmcStatusLabel(status),
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}
