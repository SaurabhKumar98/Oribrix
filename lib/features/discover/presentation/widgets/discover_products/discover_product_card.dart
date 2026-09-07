import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/bulk_pricing_bottomsheet.dart';

Widget discoverProductCard(BuildContext context, DiscoverProductModel product) {
  final hasBulkPricing = product.bulkPricing.isNotEmpty;
  final isBestSeller = product.isBestSeller;
  final isExpressDelivery = product.isExpressDelivery;
  final double rating = double.tryParse(product.rating) ?? 0.0;

  return GestureDetector(
    onTap: () {
      context.push(
        AppRoutes.productDetails,
        extra: {'productId': product.productId},
      );
    },
    child: Container(
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(
          color: context.appTheme.textSecondary.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: context.hp(18),
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppCachedImage(imageUrl: product.thumbnail, fit: BoxFit.cover),

                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                        colors: [
                          context.appTheme.black.withValues(alpha: 0.40),
                          context.appTheme.black.withValues(alpha: 0.10),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 0.80],
                      ),
                    ),
                  ),
                ),

                if (isExpressDelivery)
                  Positioned(
                    top: context.hp(0.8),
                    left: context.wp(2),
                    child: Container(
                      padding: EdgeInsets.all(context.radius(4)),
                      decoration: BoxDecoration(
                        color: context.appTheme.black.withValues(alpha: 0.70),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.flash_on_rounded,
                        size: context.sp(14),
                        color: Colors.orange,
                      ),
                    ),
                  ),

                if (isBestSeller)
                  Positioned(
                    top: context.hp(0.5),
                    right: context.wp(1.5),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(2),
                        vertical: context.hp(0.3),
                      ),
                      decoration: BoxDecoration(
                        color: context.appTheme.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(context.radius(20)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: context.sp(13),
                            color: context.appTheme.warning,
                          ),
                          SizedBox(width: context.wp(0.6)),
                          Text(
                            'Best seller',
                            style: TextStyle(
                              fontSize: context.sp(10.5),
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (hasBulkPricing)
                  Positioned(
                    bottom: context.hp(0.5),
                    left: context.wp(1.5),
                    child: GestureDetector(
                      onTap: () {
                        showBulkPricingBottomSheet(context, product);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.3),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(
                            context.radius(20),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.discount_rounded,
                              size: context.sp(12),
                              color: context.appTheme.primary,
                            ),
                            SizedBox(width: context.wp(0.6)),
                            Text(
                              'Unlock Bulk Price',
                              style: TextStyle(
                                fontSize: context.sp(10.5),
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

          Padding(
            padding: EdgeInsets.fromLTRB(
              context.wp(3),
              context.hp(1),
              context.wp(3),
              context.hp(1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textPrimary,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '₹${product.sellingPrice}',
                      style: TextStyle(
                        fontSize: context.sp(17),
                        fontWeight: FontWeight.w800,
                        color: context.appTheme.primary,
                      ),
                    ),

                    if (product.mrp != product.sellingPrice) ...[
                      SizedBox(width: context.wp(1.8)),
                      Flexible(
                        child: Text(
                          '₹${product.mrp}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(12),
                            color: context.appTheme.textSecondary,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: context.appTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                if (rating > 0) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...List.generate(5, (index) {
                        final difference = rating - index;

                        return Icon(
                          difference >= 1
                              ? Icons.star_rounded
                              : difference >= 0.5
                              ? Icons.star_half_rounded
                              : Icons.star_border_rounded,
                          size: context.sp(14),
                          color: Colors.amber,
                        );
                      }),

                      SizedBox(width: context.wp(1)),

                      Text(
                        rating.toStringAsFixed(
                          rating.truncateToDouble() == rating ? 0 : 1,
                        ),
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w600,
                          color: context.appTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
