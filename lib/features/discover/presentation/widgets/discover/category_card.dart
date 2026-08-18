import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

Widget categoryCard(
  BuildContext context, {
  required String title,
  required String image,
  required bool isSelected,
}) {
  return Container(
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      // border: Border.all(
      //   color: isSelected
      //       ? context.appTheme.primary
      //       : context.appTheme.border.withValues(alpha: 0.5),
      //   width: isSelected ? 2 : 1,
      // ),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.shadow,
          blurRadius: 16,
          spreadRadius: isSelected ? 1 : 0,
          offset: const Offset(0, 5),
        ),
        if (isSelected)
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(context.radius(19)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // --------------------------------------------------
          // IMAGE
          // --------------------------------------------------
          AppCachedImage(imageUrl: image),

          // --------------------------------------------------
          // BOTTOM GRADIENT
          // --------------------------------------------------
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75),
                  ],
                  stops: const [0.35, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // --------------------------------------------------
          // CATEGORY NAME
          // --------------------------------------------------
          Positioned(
            left: context.wp(3),
            right: context.wp(2),
            bottom: context.hp(1.2),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(15),
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.15,
                color: Colors.white,
                shadows: const [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
