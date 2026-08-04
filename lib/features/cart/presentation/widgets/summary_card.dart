import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/widgets/price_row.dart';

Widget summaryCard(BuildContext context, CartState state) {
  final cart = state.cart;

  if (cart == null) return const SizedBox();

  final List<Widget> rows = [];

  void addRow({
    required String title,
    required double? value,
    bool negative = false,
    bool isBold = false,
  }) {
    if (value == null) return;
    if (value == 0 && !isBold) return;

    rows.add(
      priceRow(
        context,
        title,
        "${negative ? "- " : ""}₹${value.toStringAsFixed(2)}",
        isBold: isBold,
      ),
    );

    rows.add(SizedBox(height: context.hp(1.2)));
  }

  addRow(title: "Subtotal", value: cart.cartSubTotal);

  addRow(title: "GST", value: cart.cartTaxTotal);

  addRow(title: "Delivery Charges", value: cart.deliveryCharges);

  addRow(title: "Discount", value: cart.cartDiscount, negative: true);

  if (rows.isNotEmpty) {
    rows.add(
      Padding(
        padding: EdgeInsets.symmetric(vertical: context.hp(1.5)),
        child: Divider(color: context.appTheme.border, height: 1),
      ),
    );
  }

  addRow(title: "Grand Total", value: cart.cartTotal, isBold: true);

  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(context.wp(5)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Column(children: rows),
  );
}
