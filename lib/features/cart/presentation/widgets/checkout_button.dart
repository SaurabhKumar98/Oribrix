import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';

Widget checkoutButton(BuildContext context, CartState state) {
  return InkWell(
    borderRadius: BorderRadius.circular(context.radius(40)),
    onTap: state.placingOrder
        ? null
        : () {
            context.read<CartBloc>().add(
              PlaceOrder(
                paymentMethod: "COD",
                deliveryDate: state.isExpressDelivery
                    ? null
                    : state.selectedDeliveryDate,
                notes: "",
              ),
            );
          },
    child: Container(
      height: context.hp(7),
      decoration: BoxDecoration(
        color: context.appTheme.primary,
        borderRadius: BorderRadius.circular(context.radius(40)),
      ),
      child: Center(
        child: state.placingOrder
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.appTheme.white,
                ),
              )
            : Text(
                "Proceed to Checkout",
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.white,
                ),
              ),
      ),
    ),
  );
}
