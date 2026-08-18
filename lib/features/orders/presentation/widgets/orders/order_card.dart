import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

Widget orderCard(BuildContext context, OrderModel order) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),

    decoration: BoxDecoration(
      color: context.appTheme.white,

      borderRadius: BorderRadius.circular(context.radius(26)),

      boxShadow: [
        BoxShadow(
          offset: const Offset(0, 4),
          blurRadius: 10,
          color: context.appTheme.primary.withValues(alpha: 0.15),
        ),
      ],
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
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: context.hp(0.3)),

                  Text(
                    '${order.deliveryAddress?.address} · ₹${order.payableAmount.toStringAsFixed(2)}',

                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3.5),
                vertical: context.hp(0.5),
              ),

              decoration: BoxDecoration(
                color: _statusBgColor(context, order.displayStatus),
                borderRadius: BorderRadius.circular(context.radius(10)),
              ),

              child: Text(
                order.displayStatus,

                style: TextStyle(
                  fontSize: context.sp(10),
                  fontWeight: FontWeight.bold,

                  color: _statusColor(context, order.displayStatus),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: context.hp(2)),

        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  // order.displayStatus.toLowerCase() != "delivered"
                  //     ?
                  context.push(AppRoutes.orderDetails, extra: order.id);
                  // : context.push(
                  //     AppRoutes.deliveredOrder,
                  //     extra: order.orderId,
                  //   );
                },
                child: Container(
                  height: context.hp(4.8),

                  decoration: BoxDecoration(
                    color: context.appTheme.primary.withValues(alpha: 0.15),

                    borderRadius: BorderRadius.circular(context.radius(40)),
                  ),

                  child: Center(
                    child: Text(
                      'Details',
                      // order.displayStatus.toLowerCase() != "delivered"
                      //     ? 'Details'
                      //     : 'Invoice',
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: context.wp(3)),

            if (order.displayStatus.toLowerCase() != "cancelled" &&
                order.displayStatus.toLowerCase() != "canceled") ...[
              SizedBox(width: context.wp(3)),

              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (order.displayStatus.toLowerCase() == "delivered") {
                      context.push(
                        AppRoutes.deliveredOrder,
                        extra: order.orderId,
                      );
                    } else {
                      context.push(
                        AppRoutes.orderTracking,
                        extra: order.orderId,
                      );
                    }
                  },
                  child: Container(
                    height: context.hp(4.8),
                    decoration: BoxDecoration(
                      color: order.displayStatus.toLowerCase() == "delivered"
                          ? context.appTheme.black
                          : context.appTheme.primary,
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                    child: Center(
                      child: Text(
                        order.displayStatus.toLowerCase() == "delivered"
                            ? "View Delivered"
                            : "Track",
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
          ],
        ),
      ],
    ),
  );
}

Color _statusColor(BuildContext context, String status) {
  switch (status.toLowerCase()) {
    case "delivered":
      return Colors.green;

    case "cancelled":
    case "canceled":
      return Colors.red;

    case "pending":
      return Colors.orange;

    case "confirmed":
      return Colors.blue;

    case "processing":
      return Colors.deepPurple;

    case "shipped":
      return Colors.indigo;

    case "out for delivery":
      return Colors.teal;

    default:
      return context.appTheme.primary;
  }
}

Color _statusBgColor(BuildContext context, String status) {
  return _statusColor(context, status).withValues(alpha: 0.12);
}
