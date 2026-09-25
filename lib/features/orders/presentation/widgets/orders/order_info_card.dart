import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/status_chip.dart';

class OrderInfoCard extends StatelessWidget {
  final OrderDetailsModel order;

  const OrderInfoCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appTheme.white,
        border: Border.all(color: context.appTheme.border),
        borderRadius: BorderRadius.circular(context.radius(16)),
      ),
      child: Padding(
        padding: EdgeInsets.all(context.wp(4)),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.orderId,
                    style: TextStyle(
                      color: context.appTheme.primary,
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                StatusChip(status: order.orderStatus),
              ],
            ),
            SizedBox(height: context.hp(1.5)),
            _row(context, "Payment", order.paymentMethod),
            _row(context, "Payment Status", order.paymentStatus),
            _row(
              context,
              "Created",
              DateFormatter.formatDateTime(order.createdAt?.toString()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              title,
              style: TextStyle(
                fontSize: context.sp(12),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: context.sp(12),
                fontWeight: FontWeight.w600,
                color: context.appTheme.textPrimary.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
