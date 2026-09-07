import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_event.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_state.dart';

Widget ratingSubmitButton(BuildContext context, DeliveredOrderState state) {
  return Container(
    padding: EdgeInsets.fromLTRB(
      context.wp(4),
      context.hp(1.2),
      context.wp(4),
      context.hp(1.5),
    ),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      border: Border(
        top: BorderSide(color: context.appTheme.border, width: 0.5),
      ),
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: context.hp(6),
        width: double.infinity,
        child: ElevatedButton(
          onPressed: state.isSubmitting
              ? null
              : () {
                  context.read<DeliveredOrderBloc>().add(
                    SubmitProductRatings(state.order?.orderId),
                  );
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: context.appTheme.primary,
            disabledBackgroundColor: context.appTheme.primary.withValues(
              alpha: 0.5,
            ),
            foregroundColor: context.appTheme.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.radius(14)),
            ),
          ),
          child: state.isSubmitting
              ? SizedBox(
                  width: context.wp(5),
                  height: context.wp(5),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: context.appTheme.white,
                  ),
                )
              : Text(
                  'Submit Ratings',
                  style: TextStyle(
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    ),
  );
}
