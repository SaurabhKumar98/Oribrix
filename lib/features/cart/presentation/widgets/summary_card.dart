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

    rows.add(SizedBox(height: context.hp(1)));
  }

  addRow(title: "Subtotal", value: cart.cartSubTotal);

  addRow(title: "GST", value: cart.cartTaxTotal);

  addRow(title: "Delivery Charges", value: cart.deliveryCharges);

  addRow(title: "Discount", value: cart.cartDiscount, negative: true);

  if (rows.isNotEmpty) {
    rows.add(
      Padding(
        padding: EdgeInsets.symmetric(vertical: context.hp(1)),
        child: Divider(color: context.appTheme.border, height: 1),
      ),
    );
  }

  addRow(title: "Grand Total", value: cart.cartTotal, isBold: true);

  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: context.hp(1.5)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: Row(
            children: [
              Container(
                height: context.wp(8),
                width: context.wp(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(context.radius(12)),
                  border: Border.all(color: context.appTheme.border),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: context.sp(18),
                  color: context.appTheme.textSecondary,
                ),
              ),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Text(
                  "Bill Summary",
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.hp(1)),

        Divider(height: 0.5, thickness: 0.5, color: context.appTheme.border),
         SizedBox(height: context.hp(1)),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: Column(children: rows),
        ),
        SizedBox(height: context.hp(1)),
      ],
    ),
  );
}
