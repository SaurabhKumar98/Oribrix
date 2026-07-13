import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget invoiceCard(
  BuildContext context, {
  required String title,
  required String subtitle,
}) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      border: Border.all(color: const Color(0xFFEAEAEA)),
    ),
    child: Row(
      children: [
        Container(
          width: context.wp(14),
          height: context.wp(14),
          decoration: const BoxDecoration(
            color: Color(0xFFE9F7FF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.description_outlined,
            color: Color(0xFF12A8F5),
            size: context.sp(24),
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: context.hp(0.3)),

              Text(
                subtitle,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),

        Container(
          width: context.wp(12),
          height: context.wp(12),
          decoration: const BoxDecoration(
            color: Color(0xFF12A8F5),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.download_rounded,
            color: Colors.white,
            size: context.sp(22),
          ),
        ),
      ],
    ),
  );
}
