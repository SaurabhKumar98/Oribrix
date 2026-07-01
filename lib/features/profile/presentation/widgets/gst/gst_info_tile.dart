import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget gstInfoTile(
  BuildContext context, {
  required String title,
  required String value,
  bool isLast = false,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(5),
      vertical: context.hp(2.2),
    ),

    decoration: BoxDecoration(
      border: isLast
          ? null
          : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
    ),

    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: context.wp(26),

          child: Text(
            title,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        ),

        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF222222),
            ),
          ),
        ),
      ],
    ),
  );
}
