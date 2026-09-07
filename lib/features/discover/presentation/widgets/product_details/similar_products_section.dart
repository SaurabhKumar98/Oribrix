import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';

class SimilarProductsSection extends StatelessWidget {
  final List<SimilarProductModel> products;

  const SimilarProductsSection({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: _buildHeader(context),
        ),

        SizedBox(
          height: context.hp(30),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(top: context.hp(1)),
            itemCount: products.length,
            separatorBuilder: (_, __) {
              return SizedBox(width: context.wp(3));
            },
            itemBuilder: (context, index) {
              final isFirst = index == 0;
              final isLast = index == products.length - 1;

              return Padding(
                padding: EdgeInsets.only(
                  left: isFirst ? context.wp(4) : 0,
                  right: isLast ? context.wp(4) : 0,
                ),
                child: AspectRatio(
                  aspectRatio: 0.59,
                  child: _SimilarProductCard(product: products[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Similar Products',
          style: TextStyle(
            fontSize: context.sp(16),
            color: context.appTheme.textPrimary.withValues(alpha: .85),
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: context.hp(0.3)),
        Text(
          'You may also like these products',
          style: TextStyle(
            fontSize: context.sp(12),
            fontWeight: FontWeight.w500,
            color: context.appTheme.textSecondary.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _SimilarProductCard extends StatelessWidget {
  final SimilarProductModel product;

  const _SimilarProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final rating = double.tryParse(product.rating) ?? 0;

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

          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: context.appTheme.textPrimary.withValues(alpha: 0.85),
            ),
          ),

          Row(
            children: [
              Text(
                '₹${product.sellingPrice.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w800,
                  color: context.appTheme.primary,
                ),
              ),

              SizedBox(width: context.wp(2)),

              Text(
                '₹${product.mrp.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: context.sp(10.5),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.textSecondary,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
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
            offset: Offset(0, 0),
            color: context.appTheme.shadow,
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
              height: context.hp(7),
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
            bottom: context.hp(1),
            left: context.wp(2.5),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(2.3),
                vertical: context.hp(0.55),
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
                    size: context.sp(11),
                    color: context.appTheme.white,
                  ),

                  SizedBox(width: context.wp(1)),

                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: context.wp(22)),
                    child: Text(
                      product.brandName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(9),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: context.hp(1),
            right: context.wp(2.5),

            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(2.2),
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
                    size: context.sp(12),
                    color: context.appTheme.warning,
                  ),

                  SizedBox(width: context.wp(0.8)),

                  Text(
                    rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: context.sp(9),
                      fontWeight: FontWeight.w800,
                      color: context.appTheme.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
