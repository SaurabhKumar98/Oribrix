
import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

Widget buildSuggestionItem(
    BuildContext context, {
    required String? imageUrl,
    required String name,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.4),
      ),

      child: Row(
        children: [
          Container(
            height: context.wp(12),

            width: context.wp(12),

            decoration: BoxDecoration(
              color: context.appTheme.background,

              borderRadius: BorderRadius.circular(context.radius(10)),

              border: Border.all(color: context.appTheme.border),
            ),

            clipBehavior: Clip.antiAlias,

            child: imageUrl != null && imageUrl.isNotEmpty
                ?AppCachedImage(imageUrl: imageUrl)
                : Icon(
                    Icons.image_not_supported_outlined,

                    color: context.appTheme.textSecondary,

                    size: context.sp(22),
                  ),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: Text(
              name,

              maxLines: 2,

              overflow: TextOverflow.ellipsis,

              style: TextStyle(
                fontSize: context.sp(14),

                fontWeight: FontWeight.w600,

                color: context.appTheme.textPrimary,
              ),
            ),
          ),

          SizedBox(width: context.wp(2)),

          Icon(
            Icons.arrow_forward_ios_rounded,

            size: context.sp(13),

            color: context.appTheme.textSecondary,
          ),
        ],
      ),
    );
  }
