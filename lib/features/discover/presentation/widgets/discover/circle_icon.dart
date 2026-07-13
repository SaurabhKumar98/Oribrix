import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget circleIcon(BuildContext context, IconData icon) {
  return Container(
    width: context.wp(10),
    height: context.wp(10),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0xFFE3E3E3)),
    ),
    child: Icon(icon, size: context.sp(18)),
  );
}
