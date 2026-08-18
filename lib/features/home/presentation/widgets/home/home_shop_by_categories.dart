import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget shopByCategory(BuildContext context, HomeCategory category) {
  return Container(
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(22)),
      boxShadow: [
        // Soft outer shadow
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.10),
          blurRadius: 20,
          spreadRadius: 1,
          offset: const Offset(0, 6),
        ),

        BoxShadow(
          color: context.appTheme.shadow,
          blurRadius: 10,
          spreadRadius: 0,
          offset: const Offset(0, 0),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(context.radius(22)),
      child: SizedBox(
        width: double.infinity,
        height: context.hp(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // --------------------------------------------------
            // CATEGORY IMAGE
            // --------------------------------------------------
            AppCachedImage(imageUrl: category.image),

            // --------------------------------------------------
            // DARK GRADIENT
            // --------------------------------------------------
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.72),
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
              left: context.wp(3.5),
              right: context.wp(3.5),
              bottom: context.hp(1.5),
              child: Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(16),
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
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
    ),
  );
}
