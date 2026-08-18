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
                fontSize: context.sp(25),
                height: 1.1,
                fontWeight: FontWeight.bold,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(1)),

            Container(
              width: double.infinity,
              // padding: EdgeInsets.symmetric(
              //   horizontal: context.wp(1),
              //   vertical: context.hp(1.2),
              // ),
              decoration: BoxDecoration(
                // color: context.appTheme.white,
                // borderRadius: BorderRadius.circular(context.radius(18)),
                // border: Border.all(
                //   color: context.appTheme.border.withValues(alpha: 0.55),
                // ),
                // boxShadow: [
                //   BoxShadow(
                //     color: context.appTheme.primary.withValues(alpha: 0.06),
                //     blurRadius: 14,
                //     offset: const Offset(0, 5),
                //   ),
                // ],
              ),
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
                            fontSize: context.sp(12.5),
                            fontWeight: FontWeight.w800,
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
                      onTap: () {
                        context.push(
                          AppRoutes.productReviews,
                          extra: productId,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2.5),
                          vertical: context.hp(0.8),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.black,
                          borderRadius: BorderRadius.circular(
                            context.radius(10),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: context.appTheme.warning,
                              size: context.sp(17),
                            ),
                            SizedBox(height: context.hp(0.5)),
                            Text(
                              state.product?.rating ?? '0',
                              style: TextStyle(
                                fontSize: context.sp(13),
                                fontWeight: FontWeight.w900,
                                height: 1,
                                color: context.appTheme.white,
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
}
