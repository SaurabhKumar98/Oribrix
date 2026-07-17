import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const FeatureItem({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: context.spacing(54),
          height: context.spacing(54),
          decoration: BoxDecoration(
            color: context.appTheme.primary.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: context.appTheme.primary,
            size: context.sp(24),
          ),
        ),

        SizedBox(height: context.spacing(12)),

        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w600,
            color: context.appTheme.textPrimary,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
