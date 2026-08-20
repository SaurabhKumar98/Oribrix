import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget trending(BuildContext context, TrendingProduct? trending) {
  return Container(
    width: double.infinity,
    height: context.hp(13),

    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(context.radius(24)),
    ),

    child: Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(context.radius(24)),

          child: AppCachedImage(
            imageUrl: trending?.image ?? '',
            width: double.infinity,
            height: double.infinity,
          ),
        ),

        ClipRRect(
          borderRadius: BorderRadius.circular(context.radius(24)),

          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),

            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,

                  colors: [
                    context.appTheme.black.withValues(alpha: 0.15),
                    context.appTheme.black.withValues(alpha: 0.15),
                  ],
                ),
              ),
            ),
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.5),
          ),

          child: Row(
            children: [
              Container(
                width: context.wp(18),
                height: context.wp(18),

                decoration: BoxDecoration(
                  color: context.appTheme.white.withValues(alpha: 0.15),

                  borderRadius: BorderRadius.circular(context.radius(18)),
                ),

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(context.radius(15)),

                  child: AppCachedImage(imageUrl: trending?.image ?? ''),
                ),
              ),

              SizedBox(width: context.wp(3.5)),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      trending?.name ?? " -------",
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.bold,
                        color: context.appTheme.white,
                      ),
                    ),

                    // SizedBox(height: context.hp(0.4)),

                    // Text(
                    //   "₹ ${trending?.sellingPrice.toString() ?? ''}",
                    //   style: TextStyle(
                    //     fontSize: context.sp(16),
                    //     fontWeight: FontWeight.w600,
                    //     color: context.appTheme.white.withValues(alpha: 0.9),
                    //   ),
                    // ),
                  ],
                ),
              ),

              SizedBox(width: context.wp(2)),

              Container(
                width: context.wp(11),
                height: context.wp(11),

                decoration: BoxDecoration(
                  color: context.appTheme.primary,
                  borderRadius: BorderRadius.circular(context.radius(15)),
                ),

                child: Icon(
                  Icons.trending_up_rounded,
                  color: context.appTheme.white,
                  size: context.sp(22),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
