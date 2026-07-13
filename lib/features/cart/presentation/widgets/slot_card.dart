import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget slotCard(
  BuildContext context, {
  required String title,
  required String subtitle,
  bool selected = false,
}) {
  return Container(
    height: context.hp(10),
    padding: EdgeInsets.all(context.radius(2)),
    decoration: BoxDecoration(
      color: selected ? AppColors.primary : const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(context.radius(24)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF4A4A4A),
          ),
        ),

        if (subtitle.isNotEmpty) ...[
          SizedBox(height: context.hp(0.4)),

          Text(
            subtitle,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w700,
              color:selected ? Colors.white : const Color(0xFF4A4A4A),
            ),
          ),
        ],
      ],
    ),
  );
}
