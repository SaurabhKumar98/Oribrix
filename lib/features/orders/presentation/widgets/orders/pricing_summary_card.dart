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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: context.hp(1.5)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(context.wp(1.5)),
                  decoration: BoxDecoration(
                    border: Border.all(color: context.appTheme.border),
                    borderRadius: BorderRadius.circular(context.radius(8)),
                  ),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: context.appTheme.textSecondary,
                    size: context.sp(15),
                  ),
                ),
                SizedBox(width: context.wp(2)),
                Text(
                  "Bill Summary",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: context.sp(14),
                  ),
                ),
              ],
            ),
          ),

          Divider(color: context.appTheme.border),

          SizedBox(height: context.hp(1)),

          _row(context, "Subtotal", pricing.subTotal),
          _row(context, "GST ", pricing.tax),
          _row(context, "Delivery", pricing.deliveryCharge),
          _row(context, "Coupon", -pricing.couponDiscount),
          pricing.referralDiscount == 0
              ? SizedBox.shrink()
              : _row(context, "Referral", -pricing.referralDiscount),

          Divider(color: context.appTheme.border),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Grand Total",
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w600,
                      color: context.appTheme.textPrimary.withValues(
                        alpha: 0.87,
                      ),
                    ),
                  ),
                ),

                Text(
                  "₹${pricing.payableAmount.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.hp(1.5)),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String title, num value) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.hp(0.5),
        horizontal: context.wp(4),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),
          ),
          Text(
            "₹$value",
            style: TextStyle(
              fontSize: context.sp(12),
              color: context.appTheme.textPrimary.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
