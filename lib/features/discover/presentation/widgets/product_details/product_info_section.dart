import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductInfoSection extends StatelessWidget {
  final String productId;
  const ProductInfoSection({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final details = state.product!;
        final product = details.product;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(22),
                height: 1.1,
                fontWeight: FontWeight.bold,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(1)),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3),
                      vertical: context.hp(0.8),
                    ),
                    decoration: BoxDecoration(
                      color: context.appTheme.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(context.radius(13)),
                      border: Border.all(
                        color: context.appTheme.primary.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          product.brand.toUpperCase(),
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.bold,
                            color: context.appTheme.textPrimary,
                          ),
                        ),

                        SizedBox(width: context.wp(1.5)),

                        Icon(
                          Icons.verified_rounded,
                          color: context.appTheme.primary,
                          size: context.sp(17),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  if ((state.product?.rating ?? '0') != '0')
                    InkWell(
                      borderRadius: BorderRadius.circular(context.radius(14)),
                      onTap: () {
                        context.push(
                          AppRoutes.productReviews,
                          extra: productId,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.8),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.black,
                          borderRadius: BorderRadius.circular(
                            context.radius(10),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.appTheme.shadow,
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: context.appTheme.warning,
                                  size: context.sp(18),
                                ),
                                SizedBox(width: context.wp(1)),
                                Text(
                                  state.product?.rating ?? '',
                                  style: TextStyle(
                                    fontSize: context.sp(13),
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                    color: context.appTheme.white,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: context.hp(0.2)),

                            Text(
                              'View All',
                              style: TextStyle(
                                fontSize: context.sp(10.5),
                                fontWeight: FontWeight.w600,
                                height: 1,
                                color: context.appTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: context.hp(1)),

            productStatusRow(
              context,
              isBestSeller: state.product?.bestSeller ?? false,
              isExpress: state.product?.expressDelivery ?? false,
            ),

            SizedBox(height: context.hp(1)),

            Text(
              'Description',
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.bold,
                color: context.appTheme.black.withValues(alpha: 0.9),
              ),
            ),

            SizedBox(height: context.hp(0.5)),

            Text(
              product.description,
              style: TextStyle(
                fontSize: context.sp(14),
                height: 1.45,
                color: context.appTheme.textSecondary.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget productStatusRow(
    BuildContext context, {
    required bool isExpress,
    required bool isBestSeller,
  }) {
    final bool hasStatus = isExpress || isBestSeller;
    final bool hasBoth = isExpress && isBestSeller;

    if (!hasStatus) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(2),
          vertical: context.hp(1),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              context.appTheme.black.withValues(alpha: 0.95),
              context.appTheme.black.withValues(alpha: 0.80),
              context.appTheme.black.withValues(alpha: 0.65),
            ],
          ),
          borderRadius: BorderRadius.circular(context.radius(14)),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.black.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isBestSeller)
              _productStatusItem(
                context,
                icon: Icons.local_fire_department_rounded,
                title: 'Best Seller',
              ),

            if (hasBoth)
              Container(
                width: 1,
                height: context.hp(2.5),
                margin: EdgeInsets.symmetric(horizontal: context.wp(3)),
                color: context.appTheme.white.withValues(alpha: 0.15),
              ),

            if (isExpress)
              _productStatusItem(
                context,
                icon: Icons.flash_on_rounded,
                title: 'Express',
              ),
          ],
        ),
      ),
    );
  }

  Widget _productStatusItem(
    BuildContext context, {
    required IconData icon,
    required String title,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: context.wp(10),
          height: context.wp(8),
          decoration: BoxDecoration(
            color: context.appTheme.warning.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: context.sp(17),
            color: context.appTheme.warning,
          ),
        ),
        SizedBox(width: context.wp(1.5)),
        Text(
          title,
          style: TextStyle(
            fontSize: context.sp(12),
            fontWeight: FontWeight.w600,
            color: context.appTheme.white,
          ),
        ),
      ],
    );
  }
}
