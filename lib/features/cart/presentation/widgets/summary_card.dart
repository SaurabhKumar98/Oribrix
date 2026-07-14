import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/widgets/price_row.dart';

Widget summaryCard(BuildContext context, CartState state) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(context.wp(5)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(30)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Column(
      children: [
        priceRow(context, 'Subtotal', '₹63,985'),

        SizedBox(height: context.hp(1.5)),

        priceRow(context, 'GST (18%)', '₹11,517'),

        SizedBox(height: context.hp(1.5)),

        priceRow(context, 'Express delivery', '₹350'),

        Padding(
          padding: EdgeInsets.symmetric(vertical: context.hp(2)),
          child: const Divider(height: 1),
        ),

        priceRow(context, 'Total', '₹75,852', isBold: true),
      ],
    ),
  );
}
