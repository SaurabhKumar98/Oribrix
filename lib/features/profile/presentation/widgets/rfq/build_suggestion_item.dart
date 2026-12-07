
import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

Widget buildSuggestionItem(
    BuildContext context, {
    required String? imageUrl,
    required String name,
    double? price,
    double? mrp,
    String? availability,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textPrimary,
                  ),
                ),
                if (availability != null && availability.trim().isNotEmpty) ...[
                  SizedBox(height: context.hp(0.2)),
                  Text(
                    availability,
                    style: TextStyle(
                      fontSize: context.sp(11.5),
                      fontWeight: FontWeight.w700,
                      color: availability == 'Out of stock'
                          ? context.appTheme.error
                          : context.appTheme.textSecondary,
                    ),
                  ),
                ],
                if ((price != null && price > 0) ||
                    (mrp != null && mrp > 0)) ...[
                  SizedBox(height: context.hp(0.3)),
                  Row(
                    children: [
                      if (price != null && price > 0)
                        Text(
                          '₹${price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: context.sp(12.5),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.primary,
                          ),
                        ),
                      if (mrp != null && mrp > 0 && mrp != price) ...[
                        SizedBox(width: context.wp(2)),
                        Text(
                          'MRP ₹${mrp.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w600,
                            decoration: mrp > (price ?? 0)
                                ? TextDecoration.lineThrough
                                : null,
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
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
