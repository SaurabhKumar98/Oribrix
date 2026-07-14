import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/quantity_selector.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/tier_price_chip.dart';

class PricingSection extends StatelessWidget {
  const PricingSection({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product!;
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
                'RETAIL TIER PRICE',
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
                        product.price,
                        style: TextStyle(
                          fontSize: context.sp(30),
                          fontWeight: FontWeight.w800,
                          color: context.appTheme.primary,
                        ),
                      ),
                      Text(
                        'per sqft',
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
              SizedBox(height: context.hp(2)),
              Row(
                children: product.tiers
                    .map(
                      (e) => Padding(
                        padding: EdgeInsets.only(right: context.wp(2)),
                        child: TierPriceChip(tier: e),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
