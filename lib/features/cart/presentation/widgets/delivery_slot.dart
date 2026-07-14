import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/widgets/slot_card.dart';

Widget deliverySlot(BuildContext context) {
  return BlocBuilder<CartBloc, CartState>(
    builder: (context, state) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.wp(5)),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(30)),
          border: Border.all(color: context.appTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery slot',
              style: TextStyle(
                fontSize: context.sp(22),
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: context.hp(0.4)),

            Text(
              'Site B-12 · geofence verified ✓',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),

            SizedBox(height: context.hp(2)),

            Row(
              children: List.generate(state.deliverySlots.length, (index) {
                final slot = state.deliverySlots[index];

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index != state.deliverySlots.length - 1
                          ? context.wp(3)
                          : 0,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        context.read<CartBloc>().add(
                          DeliverySlotChanged(index),
                        );
                      },
                      child: slotCard(
                        context,
                        title: slot.title,
                        subtitle: slot.subtitle,
                        selected: slot.selected,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      );
    },
  );
}
