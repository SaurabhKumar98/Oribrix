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
      onTap: () {
        context.push(
          AppRoutes.productDetails,
          extra: {'productId': product.productId},
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildImageCard(context, rating)),
          SizedBox(height: context.hp(1)),
          _buildProductName(context),

          SizedBox(height: context.hp(0.25)),
          _buildPriceRow(context),
        ],
      ),
    );
  }

  Widget _buildImageCard(BuildContext context, double rating) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.shadow,
            offset: Offset(0, 0),
            blurRadius: 10,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppCachedImage(
            imageUrl: product.thumbnail,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: context.hp(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    context.appTheme.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: context.hp(1),
            right: context.wp(2.5),
            child: _buildRating(context, rating),
          ),

          Positioned(
            bottom: context.hp(1),
            left: context.wp(2.5),
            child: _buildBrand(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBrand(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.5),
        vertical: context.hp(0.6),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(context.radius(20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified,
            size: context.sp(12),
            color: context.appTheme.white,
          ),

          SizedBox(width: context.wp(1.2)),

          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.wp(25)),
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
        horizontal: context.wp(2),
        vertical: context.hp(0.5),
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

          SizedBox(width: context.wp(0.8)),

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

  Widget _buildProductName(BuildContext context) {
    return Text(
      product.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: context.sp(13),
        fontWeight: FontWeight.bold,
        color: context.appTheme.textPrimary.withValues(alpha: 0.85),
      ),
    );
  }

  Widget _buildPriceRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '₹${product.sellingPrice}',
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.w800,
            color: context.appTheme.primary,
          ),
        ),

        SizedBox(width: context.wp(2)),

        Text(
          '₹${product.mrp}',
          style: TextStyle(
            fontSize: context.sp(12),
            fontWeight: FontWeight.w500,
            color: context.appTheme.textSecondary,
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ],
    );
  }
}
