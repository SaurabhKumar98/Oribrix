import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/bulk_quantity_selector.dart';

class PricingSection extends StatelessWidget {
  const PricingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product;

        if (product == null) {
          return const SizedBox.shrink();
        }

        final discount = product.mrp > 0
            ? ((product.mrp - product.sellingPrice) / product.mrp * 100).clamp(
                0,
                100,
              )
            : 0.0;

        return Container(
          padding: EdgeInsets.all(context.wp(5)),
          decoration: BoxDecoration(
            color: context.appTheme.primary.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(context.radius(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "PRICE",
                style: TextStyle(
                  fontSize: context.sp(12),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textSecondary,
                ),
              ),

              SizedBox(height: context.hp(1)),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "₹${product.sellingPrice.toStringAsFixed(0)}",
                          style: TextStyle(
                            fontSize: context.sp(30),
                            fontWeight: FontWeight.bold,
                            color: context.appTheme.primary,
                          ),
                        ),

                        SizedBox(height: context.hp(.5)),

                        Row(
                          children: [
                            if (product.mrp > product.sellingPrice)
                              Text(
                                "₹${product.mrp.toStringAsFixed(0)}",
                                style: TextStyle(
                                  fontSize: context.sp(14),
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),

                            if (product.mrp > product.sellingPrice)
                              SizedBox(width: context.wp(2)),

                            if (product.mrp > product.sellingPrice)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(2),
                                  vertical: context.hp(.3),
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  "${discount.toStringAsFixed(0)}% OFF",
                                  style: TextStyle(
                                    fontSize: context.sp(11),
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        SizedBox(height: context.hp(1)),
                        Text(
                          "GST : ${product.gstPercentage}%",
                          style: TextStyle(
                            fontSize: context.sp(12),
                            color: context.appTheme.textSecondary,
                          ),
                        ),

                        SizedBox(height: context.hp(.5)),
                        Text(
                          product.priceType,
                          style: TextStyle(
                            fontSize: context.sp(12),
                            color: context.appTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const BulkQuantitySelector(),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
