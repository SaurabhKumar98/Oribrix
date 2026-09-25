import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';

class DeliveryAddressCard extends StatelessWidget {
  final DeliveryAddressModel address;

  const DeliveryAddressCard({super.key, required this.address});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appTheme.white,
        border: Border.all(color: context.appTheme.border),
        borderRadius: BorderRadius.circular(context.radius(16)),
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
                  padding: EdgeInsets.all(context.wp(1.5)),
                  decoration: BoxDecoration(
                    border: Border.all(color: context.appTheme.border),
                    borderRadius: BorderRadius.circular(context.radius(8)),
                  ),
                  child: Icon(
                    Icons.location_on_outlined,
                    color: context.appTheme.error,
                    size: context.sp(15),
                  ),
                ),
                SizedBox(width: context.wp(2)),
                Text(
                  "Delivery Address",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: context.sp(14),
                  ),
                ),
              ],
            ),
          ),

          Divider(color: context.appTheme.border),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address.fullName,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textPrimary.withValues(alpha: 0.85),
                  ),
                ),

                SizedBox(height: context.hp(0.25)),

                Text(
                  "${address.landmark}, ${address.address}",
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),

                Text(
                  "${address.city}, ${address.state}",
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),

                Text(
                  address.pinCode.toString(),
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),
                SizedBox(height: context.hp(1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
