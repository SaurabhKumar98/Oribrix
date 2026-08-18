import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

import 'bulk_pricing_bottomsheet.dart';

Widget discoverProductCard(BuildContext context, DiscoverProductModel product) {
  final hasBulkPricing = product.bulkPricing.isNotEmpty;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      GestureDetector(
        onTap: () {
          context.push(
            AppRoutes.productDetails,
            extra: {'productId': product.productId},
          );
        },
        child: AspectRatio(
          aspectRatio: 0.82,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.radius(17)),
              boxShadow: [
                BoxShadow(
                  color: context.appTheme.shadow,
                  blurRadius: 12,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),

                BoxShadow(
                  color: context.appTheme.primary.withValues(alpha: 0.08),
                  blurRadius: 18,
                  spreadRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.radius(17)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppCachedImage(
                    imageUrl: product.thumbnail,
                    fit: BoxFit.cover,
                  ),

                  if (hasBulkPricing)
                    Positioned(
                      top: context.wp(2),
                      right: context.wp(2),
                      child: GestureDetector(
                        onTap: () {
                          showBulkPricingBottomSheet(context, product);
                        },
                        child: Container(
                          width: context.wp(8),
                          height: context.wp(8),
                          decoration: BoxDecoration(
                            color: context.appTheme.black.withValues(alpha: 0.20),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: context.sp(15),
                            color: context.appTheme.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),

      SizedBox(height: context.hp(0.7)),

      Text(
        product.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: context.sp(15),
          fontWeight: FontWeight.w600,
          color: context.appTheme.textPrimary,
        ),
      ),

      SizedBox(height: context.hp(0.45)),

      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '₹${product.sellingPrice}',
            style: TextStyle(
              fontSize: context.sp(17),
              height: 1,
              fontWeight: FontWeight.bold,
              color: context.appTheme.primary,
            ),
          ),

          if (product.mrp != product.sellingPrice) ...[
            SizedBox(width: context.wp(1.5)),

            Flexible(
              child: Text(
                '₹${product.mrp}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(11),
                  color: context.appTheme.textSecondary,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ),
          ],
        ],
      ),
    ],
  );
}
