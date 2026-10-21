import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';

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

        final theme = context.appTheme;
        final double mrp = product.mrp.toDouble();
        final double selling = product.sellingPrice.toDouble();
        final bool hasDiscount = mrp > selling && mrp > 0;
        final double discount = hasDiscount
            ? ((mrp - selling) / mrp * 100).clamp(0.0, 100.0).toDouble()
            : 0.0;
        final double savings = hasDiscount ? mrp - selling : 0.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: context.wp(2.5),
              runSpacing: context.hp(0.3),
              children: [
                Text(
                  '₹${selling.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: context.sp(26),
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
                if (hasDiscount)
                  Text(
                    '₹${mrp.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: context.sp(13.5),
                      fontWeight: FontWeight.w500,
                      color: theme.textSecondary,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: theme.textSecondary,
                    ),
                  ),
                if (hasDiscount)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(2),
                      vertical: context.hp(0.3),
                    ),
                    decoration: BoxDecoration(
                      color: kProductSuccess,
                      borderRadius: BorderRadius.circular(context.radius(6)),
                    ),
                    child: Text(
                      '${discount.toStringAsFixed(0)}% OFF',
                      style: TextStyle(
                        fontSize: context.sp(10.5),
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            if (hasDiscount) ...[
              SizedBox(height: context.hp(0.5)),
              Text(
                'You save ₹${savings.toStringAsFixed(0)} on every unit',
                style: TextStyle(
                  fontSize: context.sp(12),
                  fontWeight: FontWeight.w700,
                  color: kProductSuccess,
                ),
              ),
            ],
            SizedBox(height: context.hp(0.8)),
            Row(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: context.sp(14),
                  color: theme.textSecondary,
                ),
                SizedBox(width: context.wp(1.6)),
                Expanded(
                  child: Text(
                    'GST ${product.gstPercentage}% (${product.priceType})',
                    style: TextStyle(
                      fontSize: context.sp(11.5),
                      fontWeight: FontWeight.w500,
                      color: theme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}