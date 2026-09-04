import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_event.dart';
import 'package:housizy/features/orders/presentation/widgets/reorder_history/order_action_button.dart';

Widget reorderOrderCard(
  BuildContext context,
  OrderModel order,
  bool isLoading,
) {
  final itemNames = order.items
      .map((item) => item.productName)
      .where((name) => name.trim().isNotEmpty)
      .toList();

  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      boxShadow: [
        BoxShadow(
          offset: const Offset(0, 4),
          blurRadius: 10,
          color: context.appTheme.primary.withValues(alpha: 0.15),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          order.orderId,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.bold,
            color: context.appTheme.textPrimary,
          ),
        ),

        SizedBox(height: context.hp(0.6)),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(2.5),
                vertical: context.hp(0.35),
              ),
              decoration: BoxDecoration(
                color: context.appTheme.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(context.radius(40)),
              ),
              child: Text(
                order.displayStatus,
                style: TextStyle(
                  fontSize: context.sp(10.5),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.success,
                ),
              ),
            ),
            Text(
              '₹${order.payableAmount}',
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.bold,
                color: context.appTheme.primary,
              ),
            ),
          ],
        ),

        SizedBox(height: context.hp(0.7)),

        if (itemNames.isEmpty)
          Text(
            'No items available',
            style: TextStyle(
              fontSize: context.sp(13),
              color: context.appTheme.textSecondary,
            ),
          )
        else
          ...itemNames.map((name) {
            return Padding(
              padding: EdgeInsets.only(bottom: context.hp(0.4)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: context.hp(0.7)),
                    child: Icon(
                      Icons.circle,
                      size: context.sp(5),
                      color: context.appTheme.primary,
                    ),
                  ),

                  SizedBox(width: context.wp(2)),

                  Expanded(
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w600,
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

        SizedBox(height: context.hp(1.2)),

        Row(
          children: [
            Expanded(
              child: orderActionButton(
                context,
                text: 'Details',
                isPrimary: false,
                onTap: () {
                  context.push(AppRoutes.orderDetails, extra: order.id);
                },
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: orderActionButton(
                context,
                text: 'Reorder',
                isPrimary: true,
                onTap: () {
                  context.read<ReorderHistoryBloc>().add(ReOrder(order.id));
                },
                isLoading: isLoading,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
