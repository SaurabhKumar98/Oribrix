import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';

class PricingSummaryCard extends StatelessWidget {
  final OrderDetailsModel pricing;

  const PricingSummaryCard({super.key, required this.pricing});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: .5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(context.wp(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Price Summary",
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: context.hp(2)),

            _row("Subtotal", pricing.subTotal),
            _row("GST ", pricing.tax),
            _row("Delivery", pricing.deliveryCharge),
            _row("Coupon", -pricing.couponDiscount),
            pricing.referralDiscount == 0
                ? SizedBox.shrink()
                : _row("Referral", -pricing.referralDiscount),

            Divider(color: context.appTheme.border),

            Row(
              children: [
                Expanded(
                  child: Text(
                    "Grand Total",
                    style: TextStyle(
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Text(
                  "₹${pricing.payableAmount.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: context.sp(18),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, num value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text("₹$value"),
        ],
      ),
    );
  }
}
