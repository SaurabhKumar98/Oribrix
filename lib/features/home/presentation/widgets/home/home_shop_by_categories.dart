import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget shopByCategory(BuildContext context, HomeCategory category) {
  return Container(
    decoration: BoxDecoration(
      color: context.appTheme.white,

      borderRadius: BorderRadius.circular(context.radius(24)),

      border: Border.all(color: context.appTheme.border),
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(context.radius(24)),
            ),

            child: AppCachedImage(imageUrl: category.image),
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(2.5),
            vertical: context.hp(0.5),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                category.name,

                maxLines: 1,
                overflow: TextOverflow.ellipsis,

                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
