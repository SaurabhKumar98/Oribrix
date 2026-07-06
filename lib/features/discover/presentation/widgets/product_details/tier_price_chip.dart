import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_price_tier_model.dart';

class TierPriceChip extends StatelessWidget {
  final ProductPriceTierModel tier;
  const TierPriceChip({super.key, required this.tier});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(6),
        vertical: context.hp(1),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        children: [
          Text(
            tier.quantity,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: context.hp(0.4)),
          Text(
            tier.price,
            style: TextStyle(
              fontSize: context.sp(13),
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
