import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget categoryCard(
  BuildContext context, {
  required String title,
  required String image,
  required bool isSelected,
}) {
  return Container(
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      border: Border.all(
        color: isSelected ? context.appTheme.primary : context.appTheme.border,
        width: isSelected ? 2 : 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(context.radius(24)),
              topRight: Radius.circular(context.radius(24)),
            ),
            child: Image.asset(
              image,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(
            vertical: context.hp(0.5),
            horizontal: context.wp(3),
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
              color: context.appTheme.black,
            ),
          ),
        ),
      ],
    ),
  );
}
