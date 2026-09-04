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
      boxShadow: [
        BoxShadow(
          color: context.appTheme.shadow,
          blurRadius: 5,
          spreadRadius: 1,
          offset: const Offset(0, 0),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(context.radius(19)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppCachedImage(imageUrl: image),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    context.appTheme.black.withValues(alpha: 0.75),
                  ],
                  stops: const [0.35, 0.55, 1.0],
                ),
              ),
            ),
          ),

          Positioned(
            left: context.wp(1),
            right: context.wp(1),
            bottom: context.hp(1),
            child: Text(
              title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(14),
                height: 1.1,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.15,
                color: context.appTheme.white,
                shadows: [
                  Shadow(
                    color: context.appTheme.black.withValues(alpha: 0.54),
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
