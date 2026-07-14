import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';

Widget checkoutButton(BuildContext context, CartState state) {
  return Container(
    height: context.hp(7),
    decoration: BoxDecoration(
      color: context.appTheme.primary,
      borderRadius: BorderRadius.circular(context.radius(40)),
    ),
    child: Center(
      child: Text(
        'Proceed to Checkout',
        style: TextStyle(
          fontSize: context.sp(16),
          fontWeight: FontWeight.w700,
          color: context.appTheme.white,
        ),
      ),
    ),
  );
}
