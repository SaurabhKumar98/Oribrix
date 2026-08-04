import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';

class DeliveryBreakdownCard extends StatelessWidget {
  final List<DeliveryBreakdownModel> deliveries;

  const DeliveryBreakdownCard({super.key, required this.deliveries});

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
              "Delivery Details",
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: context.hp(2)),

            ...deliveries.map(
              (e) => Padding(
                padding: EdgeInsets.only(bottom: context.hp(1.8)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.warehouseName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),

                    const SizedBox(height: 8),

                    _row("Delivery Type", e.deliveryType),
                    _row("Distance", "${e.distanceKm} km"),
                    _row("Charge", "₹${e.charge}"),

                    Divider(color: context.appTheme.border),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text(value),
        ],
      ),
    );
  }
}
