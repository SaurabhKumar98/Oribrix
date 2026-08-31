import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/bulk_pricing_bottomsheet.dart';

Widget discoverProductCard(BuildContext context, DiscoverProductModel product) {
  final hasBulkPricing = product.bulkPricing.isNotEmpty;
  final isBestSeller = product.isBestSeller;
  final isExpressDelivery = product.isExpressDelivery;
  final double rating = double.tryParse(product.rating) ?? 0.0;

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
              borderRadius: BorderRadius.circular(context.radius(20)),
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
              borderRadius: BorderRadius.circular(context.radius(20)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppCachedImage(
                    imageUrl: product.thumbnail,
                    fit: BoxFit.cover,
                  ),

                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                          colors: [
                            context.appTheme.black.withValues(alpha: 0.55),
                            context.appTheme.black.withValues(alpha: 0.25),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.35, 0.75],
                        ),
                      ),
                    ),
                  ),

                  if (isBestSeller)
                    Positioned(
                      top: context.hp(0.75),
                      right: context.wp(2),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.25),
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              context.appTheme.black.withValues(alpha: 0.75),
                              context.appTheme.black.withValues(alpha: 0.55),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            context.radius(20),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: context.sp(13),
                              color: context.appTheme.warning,
                            ),
                            SizedBox(width: context.wp(0.5)),
                            Text(
                              'Best seller',
                              style: TextStyle(
                                fontSize: context.sp(11.5),
                                fontWeight: FontWeight.w600,
                                color: context.appTheme.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (isExpressDelivery)
                    Positioned(
                      top: context.hp(0.75),
                      left: context.wp(2),
                      child: Container(
                        padding: EdgeInsets.all(context.radius(3)),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              context.appTheme.black.withValues(alpha: 0.75),
                              context.appTheme.black.withValues(alpha: 0.55),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.flash_on_rounded,
                              size: context.sp(13),
                              color: Colors.orange,
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (hasBulkPricing)
                    Positioned(
                      bottom: context.hp(0.75),
                      left: context.wp(2),
                      child: GestureDetector(
                        onTap: () {
                          showBulkPricingBottomSheet(context, product);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(2),
                            vertical: context.hp(0.25),
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                context.appTheme.black.withValues(alpha: 0.75),
                                context.appTheme.black.withValues(alpha: 0.55),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                              context.radius(20),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.discount,
                                size: context.sp(12),
                                color: context.appTheme.primary,
                              ),
                              SizedBox(width: context.wp(0.5)),
                              Text(
                                'Unlock Bulk Price',
                                style: TextStyle(
                                  fontSize: context.sp(11.5),
                                  fontWeight: FontWeight.w600,
                                  color: context.appTheme.white,
                                ),
                              ),
                            ],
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

      SizedBox(height: context.hp(0.45)),

      if (rating > 0) ...[
        SizedBox(width: context.wp(2)),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...List.generate(5, (index) {
              final difference = rating - index;

              return Icon(
                difference >= 1
                    ? Icons.star
                    : difference >= 0.5
                    ? Icons.star_half
                    : Icons.star_border,
                size: context.sp(15),
                color: Colors.amber,
              );
            }),

            SizedBox(width: context.wp(1)),

            Text(
              rating.toStringAsFixed(
                rating.truncateToDouble() == rating ? 0 : 1,
              ),
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w600,
                color: context.appTheme.textPrimary,
              ),
            ),
          ],
        ),
      ],
    ],
  );
}
