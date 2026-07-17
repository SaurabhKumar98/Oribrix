import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/order_model.dart';

Widget orderCard(BuildContext context, OrderModel order) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),

    decoration: BoxDecoration(
      color: context.appTheme.white,

      borderRadius: BorderRadius.circular(context.radius(26)),

      border: Border.all(color: context.appTheme.border),
    ),

    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    order.orderId,

                    style: TextStyle(
                      fontSize: context.sp(22),
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: context.hp(0.3)),

                  Text(
                    '${order.site} · ${order.amount}',

                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(0.7),
              ),

              decoration: BoxDecoration(
                color: order.isDelivered
                    ? Colors.green.withValues(alpha: 0.15)
                    : context.appTheme.primary.withValues(alpha: 0.15),

                borderRadius: BorderRadius.circular(context.radius(30)),
              ),

              child: Text(
                order.status,

                style: TextStyle(
                  fontSize: context.sp(12),
                  fontWeight: FontWeight.w700,

                  color: order.isDelivered
                      ? Colors.green
                      : context.appTheme.primary,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: context.hp(2)),

        Row(
          children: [
            Expanded(
              child: Container(
                height: context.hp(4.8),

                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: 0.15),

                  borderRadius: BorderRadius.circular(context.radius(40)),
                ),

                child: Center(
                  child: Text(
                    'Invoice',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              flex: 1,
              child: GestureDetector(
                onTap: () {
                  order.isDelivered
                      ? context.push(
                          AppRoutes.deliveredOrder,
                          extra: order.orderId,
                        )
                      : context.push(
                          AppRoutes.orderTracking,
                          extra: order.orderId,
                        );
                },

                child: Container(
                  height: context.hp(4.8),

                  decoration: BoxDecoration(
                    color: order.isDelivered
                        ? context.appTheme.black
                        : context.appTheme.primary,

                    borderRadius: BorderRadius.circular(context.radius(40)),
                  ),

                  child: Center(
                    child: Text(
                      order.isDelivered ? 'View Delivered' : 'Track',

                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
