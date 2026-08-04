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
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        border: Border.all(color: context.appTheme.border),
        borderRadius: BorderRadius.circular(context.radius(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Delivery Address",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: context.sp(18),
            ),
          ),
          SizedBox(height: context.hp(0.25)),
          Divider(color: context.appTheme.border),
          SizedBox(height: context.hp(0.25)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on, color: context.appTheme.error),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.fullName,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.bold,
                        color: context.appTheme.textPrimary,
                      ),
                    ),

                    SizedBox(height: context.hp(0.25)),
                    Text(
                      "${address.landmark}, ${address.address}",
                      style: TextStyle(
                        fontSize: context.sp(14),
                        color: context.appTheme.textSecondary,
                      ),
                    ),

                    Text(
                      "${address.city}, ${address.state}",
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w500,
                        color: context.appTheme.textSecondary,
                      ),
                    ),

                    Text(
                      address.pinCode.toString(),
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w500,
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
