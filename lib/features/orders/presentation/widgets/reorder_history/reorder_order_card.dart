import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/reorder_history/reorder_order_model.dart';
import 'package:housizy/features/orders/presentation/widgets/reorder_history/order_action_button.dart';

Widget reorderOrderCard(BuildContext context, ReorderOrderModel order) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(28)),
      boxShadow: [
        BoxShadow(
          offset: Offset(0, 4),
          blurRadius: 10,
          color: context.appTheme.primary.withValues(alpha: 0.3),
        ),
      ],
    ),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        order.orderId,
                        style: TextStyle(
                          fontSize: context.sp(18),
                          fontWeight: FontWeight.w800,
                          color: context.appTheme.textPrimary,
                        ),
                      ),
                      SizedBox(width: context.wp(2)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2.5),
                          vertical: context.hp(0.3),
                        ),
                        decoration: BoxDecoration(
                          color: order.isActive
                              ? context.appTheme.primary.withValues(alpha: 0.12)
                              : Colors.green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            context.radius(40),
                          ),
                        ),
                        child: Text(
                          order.status,
                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w700,
                            color: order.isActive
                                ? context.appTheme.primary
                                : Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.hp(0.5)),
                  Text(
                    order.date,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.hp(0.7)),
                  Text(
                    order.items,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w600,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              order.amount,
              style: TextStyle(
                fontSize: context.sp(19),
                fontWeight: FontWeight.w800,
                color: context.appTheme.textPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: context.hp(1)),
        Row(
          children: [
            orderActionButton(
              onTap: () {
                if (order.isActive) {
                  context.push(AppRoutes.orderTracking, extra: order.orderId);
                } else {
                  context.push(AppRoutes.deliveredOrder, extra: order.orderId);
                }
              },
              context,
              text: order.isActive ? "Track" : "Details",
              isPrimary: false,
            ),
            SizedBox(width: context.wp(3)),
            orderActionButton(
              onTap: () {
                context.push(AppRoutes.dashboard, extra: 2);
              },
              context,
              text: "↻ Reorder",
              isPrimary: true,
            ),
          ],
        ),
      ],
    ),
  );
}
