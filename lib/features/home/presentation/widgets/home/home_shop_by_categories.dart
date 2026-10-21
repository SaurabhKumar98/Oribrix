import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget shopByCategory(BuildContext context, HomeCategory category) {
  final theme = context.appTheme;

  return Column(
    children: [
      Container(
        width: double.infinity,
        height: context.hp(9),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: theme.white,
          borderRadius: BorderRadius.circular(context.radius(18)),
          border: Border.all(color: theme.border, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: theme.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: AppCachedImage(imageUrl: category.image, fit: BoxFit.cover),
      ),
      SizedBox(height: context.hp(0.9)),
      SizedBox(
        height: context.hp(3.2),
        child: Text(
          category.name,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: context.sp(10.5),
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
      ),
    ],
  );
}