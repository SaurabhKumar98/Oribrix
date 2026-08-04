import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'bulk_pricing_bottomsheet.dart';

Widget discoverProductCard(BuildContext context, DiscoverProductModel product) {
  return InkWell(
    borderRadius: BorderRadius.circular(context.radius(22)),
    onTap: () {
      context.push(
        AppRoutes.productDetails,
        extra: {'productId': product.productId},
      );
    },
    child: Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(22)),
        border: Border.all(color: context.appTheme.border),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.black.withValues(alpha: .04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: context.wp(21),
            height: context.wp(21),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(context.radius(18)),
              border: Border.all(color: context.appTheme.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.radius(18)),
              child: AppCachedImage(
                imageUrl: product.thumbnail,
                fit: BoxFit.contain,
              ),
            ),
          ),

          SizedBox(width: context.wp(4)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: context.sp(17),
                  ),
                ),

                SizedBox(height: context.hp(.6)),
                Row(
                  children: [
                    Icon(
                      Icons.category_rounded,
                      size: context.sp(15),
                      color: Colors.blueGrey,
                    ),

                    SizedBox(width: context.wp(1)),

                    Flexible(
                      child: Text(
                        product.subCategoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.blueGrey,
                          fontSize: context.sp(13),
                        ),
                      ),
                    ),
                    SizedBox(width: context.wp(2)),
                    Icon(
                      Icons.star_rounded,
                      color: Colors.amber,
                      size: context.sp(18),
                    ),

                    SizedBox(width: context.wp(.5)),

                    Text(
                      product.rating,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: context.sp(13),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: context.hp(.6)),
                Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: Colors.teal,
                      size: context.sp(15),
                    ),

                    SizedBox(width: context.wp(1)),

                    Expanded(
                      child: Text(
                        product.brandName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.w600,
                          fontSize: context.sp(13),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: context.hp(.8)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "₹${product.sellingPrice}",
                                style: TextStyle(
                                  fontSize: context.sp(18),
                                  fontWeight: FontWeight.bold,
                                  color: context.appTheme.primary,
                                ),
                              ),

                              SizedBox(width: context.wp(2)),

                              Text(
                                "₹${product.mrp}",
                                style: TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey,
                                  fontSize: context.sp(13),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: context.hp(.2)),

                          Text(
                            product.priceType,
                            style: TextStyle(
                              color: context.appTheme.textSecondary,
                              fontSize: context.sp(11),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: EdgeInsets.all(context.wp(2)),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.appTheme.primary.withValues(alpha: .08),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: context.sp(13),
                        color: context.appTheme.primary,
                      ),
                    ),
                  ],
                ),

                if (product.bulkPricing.isNotEmpty) ...[
                  SizedBox(height: context.hp(1)),

                  SizedBox(
                    width: double.infinity,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: () => showBulkPricingBottomSheet(context, product),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3),
                          vertical: context.hp(0.6),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.primary.withValues(
                            alpha: .08,
                          ),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: context.appTheme.primary.withValues(
                              alpha: .20,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(context.wp(1.5)),
                              decoration: BoxDecoration(
                                color: context.appTheme.primary.withValues(
                                  alpha: .15,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.local_offer_rounded,
                                color: context.appTheme.primary,
                                size: context.sp(16),
                              ),
                            ),

                            SizedBox(width: context.wp(2.5)),

                            Text(
                              "View Bulk Prices",
                              style: TextStyle(
                                color: context.appTheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: context.sp(13),
                              ),
                            ),

                            SizedBox(width: context.wp(3)),

                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: context.sp(12),
                              color: context.appTheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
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
