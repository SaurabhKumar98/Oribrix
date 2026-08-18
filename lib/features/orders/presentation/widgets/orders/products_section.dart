import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';
import 'product_item_card.dart';

class ProductsSection extends StatelessWidget {
  final List<OrderItemModel> items;
  final String orderId;

  const ProductsSection({
    super.key,
    required this.items,
    required this.orderId,
  });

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Products",
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: context.hp(2)),
            ...items
                .map((e) => ProductItemCard(item: e, orderId: orderId))
                .toList(),
          ],
        ),
      ),
    );
  }
}
