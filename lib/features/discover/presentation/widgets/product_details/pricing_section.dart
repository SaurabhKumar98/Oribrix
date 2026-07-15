import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/quantity_selector.dart';

class PricingSection extends StatelessWidget {
  const PricingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final pricing = state.product!.pricing;
        final inventory = state.product!.inventory;

        return Container(
          padding: EdgeInsets.all(context.wp(5)),
          decoration: BoxDecoration(
            color: context.appTheme.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(context.radius(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PRICE',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textSecondary,
                ),
              ),

              SizedBox(height: context.hp(1)),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹${pricing.sellingPrice.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: context.sp(30),
                          fontWeight: FontWeight.w800,
                          color: context.appTheme.primary,
                        ),
                      ),

                      SizedBox(height: context.hp(.4)),

                      Row(
                        children: [
                          Text(
                            '₹${pricing.mrp.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                            ),
                          ),

                          SizedBox(width: context.wp(2)),

                          Text(
                            '${pricing.discountPercentage.toStringAsFixed(0)}% OFF',
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w700,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: context.hp(.6)),

                      Text(
                        'Minimum Order : ${inventory.minOrderQuantity}',
                        style: TextStyle(
                          fontSize: context.sp(12),
                          color: context.appTheme.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const QuantitySelector(),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}