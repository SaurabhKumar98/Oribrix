import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';

Widget gstSelectionCard(BuildContext context) {
  return BlocBuilder<CartBloc, CartState>(
    builder: (context, state) {
      final gstNumber = state.cart?.gstNumber.trim() ?? '';
      final hasGstNumber = gstNumber.isNotEmpty;
      final isGstOpted = state.cart?.gstSelected ?? false;

      void toggleGST() {
        if (!hasGstNumber) return;

        context.read<CartBloc>().add(
          UpdateCartInstructions(isGSTSelected: !isGstOpted),
        );
      }

      void addGST() {
        context.push(AppRoutes.gstBilling);
      }

      return Container(
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(15)),
          border: Border.all(color: context.appTheme.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(context.radius(15)),
          onTap: hasGstNumber ? toggleGST : addGST,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(1),
            ),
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
                    Icons.percent_rounded,
                    size: context.sp(15),
                    color: context.appTheme.textSecondary,
                  ),
                ),
                SizedBox(width: context.wp(3)),
                Expanded(
                  child: hasGstNumber
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "GST Number",
                              style: TextStyle(
                                fontSize: context.sp(14),
                                fontWeight: FontWeight.w700,
                                color: context.appTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: context.hp(.3)),
                            Text(
                              gstNumber,
                              style: TextStyle(
                                fontSize: context.sp(12),
                                color: context.appTheme.textSecondary,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          "Add GSTIN",
                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                ),
                if (hasGstNumber)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: toggleGST,
                    child: Padding(
                      padding: EdgeInsets.all(context.wp(1)),
                      child: IgnorePointer(
                        child: Radio<bool>(
                          value: true,
                          groupValue: isGstOpted,
                          onChanged: (_) {},
                        ),
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.chevron_right_rounded,
                    size: context.sp(24),
                    color: context.appTheme.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
