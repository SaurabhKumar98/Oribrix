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
                    Icons.inventory_2_outlined,
                    color: context.appTheme.textSecondary,
                    size: context.sp(20),
                  ),
                ),

                SizedBox(width: context.wp(2)),
                Text(
                  "Products",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: context.sp(16),
                  ),
                ),
              ],
            ),
          ),

          Divider(color: context.appTheme.border),

          SizedBox(height: context.hp(0.5)),
          ...items
              .map(
                (e) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
                  child: ProductItemCard(item: e, orderId: orderId),
                ),
              )
              .toList(),
        ],
      ),
    );
  }
}
