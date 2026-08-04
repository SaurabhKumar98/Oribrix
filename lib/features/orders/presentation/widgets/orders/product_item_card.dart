import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';

class ProductItemCard extends StatelessWidget {
  final OrderItemModel item;

  const ProductItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.hp(1.8)),
      padding: EdgeInsets.all(context.wp(3.5)),
      decoration: BoxDecoration(
        color: context.appTheme.primary.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: context.appTheme.border.withValues(alpha: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: context.wp(18),
            height: context.wp(18),
            decoration: BoxDecoration(
              color: context.appTheme.background,
              borderRadius: BorderRadius.circular(context.radius(14)),
              border: Border.all(color: context.appTheme.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.radius(14)),
              child: AppCachedImage(
                imageUrl: item.productImage,
                fit: BoxFit.cover,
              ),
            ),
          ),

          SizedBox(width: context.wp(3.5)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(context.wp(3)),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(context.radius(12)),
                    border: Border.all(
                      color: context.appTheme.primary.withValues(alpha: .2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(15),
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.textPrimary,
                        ),
                      ),

                      SizedBox(height: context.hp(1)),
                      _priceRow(
                        context,
                        "Price",
                        "₹${item.price.toStringAsFixed(2)} × ${item.quantity}",
                      ),

                      SizedBox(height: context.hp(.7)),

                      _priceRow(
                        context,
                        item.priceType.contains("Inclusive")
                            ? "Inclusive of GST (${item.gstPercentage.toString()}%)"
                            : "GST (${item.gstPercentage.toString()}%)",
                        item.priceType.contains("Inclusive")
                            ? ""
                            : "₹${item.itemTax.toStringAsFixed(2)}",
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: context.hp(1)),
                        child: Divider(
                          color: context.appTheme.border,
                          thickness: 1,
                          height: 1,
                        ),
                      ),

                      _priceRow(
                        context,
                        "Total",
                        "₹${item.totalAmount.toStringAsFixed(2)}",
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
    BuildContext context,
    String title,
    String value, {
    bool isTotal = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: context.sp(isTotal ? 14 : 13),
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: isTotal
                  ? context.appTheme.textPrimary
                  : context.appTheme.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: context.sp(isTotal ? 16 : 13),
            fontWeight: FontWeight.w700,
            color: isTotal
                ? context.appTheme.primary
                : context.appTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
