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
        BoxShadow(
          color: context.appTheme.black.withValues(alpha: 0.10),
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
            AppCachedImage(imageUrl: category.image),

            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      context.appTheme.black.withValues(alpha: 0.05),
                      context.appTheme.black.withValues(alpha: 0.72),
                    ],
                    stops: const [0.35, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            Positioned(
              left: context.wp(2),
              right: context.wp(2),
              bottom: context.hp(1),
              child: Text(
                category.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(15),
                  height: 1.15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                  color: context.appTheme.white,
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
