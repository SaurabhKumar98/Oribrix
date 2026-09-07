import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';

class BestSellerCard extends StatelessWidget {
  final BestSellerProduct product;

  const BestSellerCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final rating = double.tryParse(product.rating.toString()) ?? 0;

    return InkWell(
      borderRadius: BorderRadius.circular(context.radius(18)),
      onTap: () {
        context.push(
          AppRoutes.productDetails,
          extra: {'productId': product.productId},
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(18)),
          border: Border.all(
            color: context.appTheme.textSecondary.withValues(alpha: 0.10),
          ),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.shadow.withValues(alpha: 0.08),
              blurRadius: 5,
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
                  AppCachedImage(
                    borderRadius: BorderRadius.circular(context.radius(18)),
                    imageUrl: product.thumbnail,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),

                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            context.appTheme.black.withValues(alpha: 0.40),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: context.hp(0.8),
                    right: context.wp(2),
                    child: _buildRating(context, rating),
                  ),

                  Positioned(
                    bottom: context.hp(0.8),
                    left: context.wp(2),
                    child: _buildBrand(context),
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
                      fontSize: context.sp(13),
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
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.bold,
                          color: context.appTheme.primary,
                        ),
                      ),

                      SizedBox(width: context.wp(1.8)),

                      Flexible(
                        child: Text(
                          '₹${product.mrp}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textSecondary,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: context.appTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrand(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.2),
        vertical: context.hp(0.45),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(context.radius(20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_rounded,
            size: context.sp(12),
            color: context.appTheme.white,
          ),

          SizedBox(width: context.wp(1)),

          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.wp(24)),
            child: Text(
              product.brandName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(9.5),
                fontWeight: FontWeight.w700,
                color: context.appTheme.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRating(BuildContext context, double rating) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(1.8),
        vertical: context.hp(0.4),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(context.radius(20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: context.sp(13),
            color: context.appTheme.warning,
          ),

          SizedBox(width: context.wp(0.7)),

          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: context.sp(9.5),
              fontWeight: FontWeight.w800,
              color: context.appTheme.white,
            ),
          ),
        ],
      ),
    );
  }
}
