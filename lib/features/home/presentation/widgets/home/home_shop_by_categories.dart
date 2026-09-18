import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget shopByCategory(BuildContext context, HomeCategory category) {
  return Column(
    children: [
      Container(
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(15)),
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
          borderRadius: BorderRadius.circular(context.radius(15)),
          child: SizedBox(
            width: double.infinity,
            height: context.hp(9),
            child: AppCachedImage(imageUrl: category.image),
          ),
        ),
      ),

      SizedBox(height: context.hp(1)),

      SizedBox(
        height: context.hp(3),
        child: Text(
          category.name,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: context.sp(11),
            height: 1,
            fontWeight: FontWeight.w600,
            color: context.appTheme.textPrimary,
          ),
        ),
      ),
    ],
  );
}
