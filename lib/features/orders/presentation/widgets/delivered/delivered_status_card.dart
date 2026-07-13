import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget deliveredStatusCard(
  BuildContext context, {
  required String title,
  required String subtitle,
}) {
  return Container(
    padding: EdgeInsets.all(context.wp(6)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(28)),
      border: Border.all(color: const Color(0xFFEAEAEA)),
    ),
    child: Column(
      children: [
        Container(
          width: context.wp(18),
          height: context.wp(18),
          decoration: const BoxDecoration(
            color: Color(0xFF12A8F5),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check, color: Colors.white, size: context.sp(32)),
        ),

        SizedBox(height: context.hp(1)),

        Text(
          title,
          style: TextStyle(
            fontSize: context.sp(22),
            fontWeight: FontWeight.w800,
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ],
    ),
  );
}
