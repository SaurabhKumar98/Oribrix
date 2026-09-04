import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:intl/intl.dart';

Widget deliveryPreference(BuildContext context) {
  return BlocBuilder<CartBloc, CartState>(
    builder: (context, state) {
      final hasExpressDelivery =
          state.cart?.items.any((item) => item.isExpressEligible == true) ??
          false;

      return Container(
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(15)),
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
                      Icons.local_shipping_outlined,
                      size: context.sp(18),
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(width: context.wp(3)),

                  Expanded(
                    child: Text(
                      "Delivery Preference",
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

            Divider(
              height: 0.5,
              thickness: 0.75,
              color: context.appTheme.border,
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: context.hp(1.5)),
                  if (hasExpressDelivery) ...[
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        context.read<CartBloc>().add(
                          UpdateCartInstructions(isExpressOpted: true),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.all(context.wp(4)),
                        decoration: BoxDecoration(
                          color: state.cart?.isExpressOpted ?? false
                              ? context.appTheme.primary.withValues(alpha: .08)
                              : context.appTheme.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: state.cart?.isExpressOpted ?? false
                                ? context.appTheme.primary
                                : context.appTheme.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.flash_on_rounded,
                              color: Colors.orange,
                            ),

                            SizedBox(width: context.wp(3)),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Express Delivery",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: context.sp(14),
                                      color: context.appTheme.textPrimary
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),

                                  SizedBox(height: context.hp(.3)),

                                  Text(
                                    "Get it within 2-4 hours",
                                    style: TextStyle(
                                      color: context.appTheme.textSecondary,
                                      fontSize: context.sp(12),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Radio<bool>(
                              value: true,
                              groupValue: state.cart?.isExpressOpted ?? false,
                              onChanged: (_) {
                                context.read<CartBloc>().add(
                                  SelectExpressDelivery(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: context.hp(1.5)),
                  ],

                  InkWell(
                    borderRadius: BorderRadius.circular(context.radius(18)),
                    onTap: () async {
                      final now = DateTime.now();

                      final picked = await showDatePicker(
                        context: context,
                        initialDate: state.selectedDeliveryDate ?? now,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 7)),
                      );

                      if (picked != null) {
                        context.read<CartBloc>().add(
                          SelectScheduledDelivery(picked),
                        );

                        context.read<CartBloc>().add(
                          UpdateCartInstructions(isExpressOpted: false),
                        );
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(context.wp(4)),
                      decoration: BoxDecoration(
                        color: !(state.cart?.isExpressOpted ?? false)
                            ? context.appTheme.primary.withValues(alpha: .08)
                            : context.appTheme.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: !(state.cart?.isExpressOpted ?? false)
                              ? context.appTheme.primary
                              : context.appTheme.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_month_rounded,
                            color: context.appTheme.primary,
                          ),

                          SizedBox(width: context.wp(3)),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Schedule Delivery",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: context.sp(14),
                                    color: context.appTheme.textPrimary
                                        .withValues(alpha: 0.85),
                                  ),
                                ),

                                SizedBox(height: context.hp(.3)),

                                Text(
                                  DateFormat("dd MMM yyyy").format(
                                    state.selectedDeliveryDate ??
                                        DateTime.now(),
                                  ),
                                  style: TextStyle(
                                    color: context.appTheme.textSecondary,
                                    fontSize: context.sp(12),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Radio<bool>(
                            value: true,
                            groupValue: !(state.cart?.isExpressOpted ?? false),
                            onChanged: (_) async {
                              final now = DateTime.now();

                              final picked = await showDatePicker(
                                context: context,
                                initialDate: state.selectedDeliveryDate ?? now,
                                firstDate: now,
                                lastDate: now.add(const Duration(days: 7)),
                              );

                              if (picked != null) {
                                context.read<CartBloc>().add(
                                  SelectScheduledDelivery(picked),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(1.5)),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
