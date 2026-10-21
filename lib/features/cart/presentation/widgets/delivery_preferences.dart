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
      final theme = context.appTheme;

      final hasExpressDelivery =
          state.cart?.items.any((item) => item.isExpressEligible == true) ??
          false;
      final isExpress = state.cart?.isExpressOpted ?? false;

      Future<void> selectScheduledDelivery() async {
        final now = DateTime.now();

        final picked = await showDatePicker(
          context: context,
          initialDate: state.selectedDeliveryDate ?? now,
          firstDate: now,
          lastDate: now.add(const Duration(days: 7)),
        );

        if (picked != null && context.mounted) {
          context.read<CartBloc>().add(SelectScheduledDelivery(picked));

          context.read<CartBloc>().add(
            UpdateCartInstructions(isExpressOpted: false),
          );
        }
      }

      Widget radioDot(bool selected) {
        return Container(
          width: context.sp(18),
          height: context.sp(18),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? theme.primary : theme.border,
              width: selected ? 5.5 : 1.6,
            ),
          ),
        );
      }

      Widget option({
        required IconData icon,
        required Color iconColor,
        required String title,
        required String subtitle,
        required bool selected,
        required VoidCallback onTap,
      }) {
        return InkWell(
          borderRadius: BorderRadius.circular(context.radius(14)),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3),
              vertical: context.hp(1),
            ),
            decoration: BoxDecoration(
              color: selected
                  ? theme.primary.withValues(alpha: 0.07)
                  : theme.white,
              borderRadius: BorderRadius.circular(context.radius(14)),
              border: Border.all(
                color: selected
                    ? theme.primary
                    : theme.border.withValues(alpha: 0.7),
                width: selected ? 1.2 : 0.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: context.wp(9),
                  height: context.wp(9),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(context.radius(10)),
                  ),
                  child: Icon(icon, size: context.sp(18), color: iconColor),
                ),
                SizedBox(width: context.wp(3)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: context.sp(13.5),
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.2)),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: context.wp(2)),
                radioDot(selected),
              ],
            ),
          ),
        );
      }

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.wp(3)),
        decoration: BoxDecoration(
          color: theme.white,
          borderRadius: BorderRadius.circular(context.radius(16)),
          border: Border.all(color: theme.border.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: theme.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasExpressDelivery) ...[
              option(
                icon: Icons.flash_on_rounded,
                iconColor: Colors.orange,
                title: 'Express Delivery',
                subtitle: 'Get it within 2-4 hours',
                selected: isExpress,
                onTap: () {
                  context.read<CartBloc>().add(
                    UpdateCartInstructions(isExpressOpted: true),
                  );
                },
              ),
              SizedBox(height: context.hp(1)),
            ],
            option(
              icon: Icons.calendar_month_rounded,
              iconColor: theme.primary,
              title: 'Schedule Delivery',
              subtitle: DateFormat(
                'dd MMM yyyy',
              ).format(state.selectedDeliveryDate ?? DateTime.now()),
              selected: !isExpress,
              onTap: selectScheduledDelivery,
            ),
          ],
        ),
      );
    },
  );
}