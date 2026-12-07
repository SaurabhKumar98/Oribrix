import 'package:flutter/material.dart';

import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';

class RfqHistoryProductItem extends StatelessWidget {
  final RfqHistoryProduct product;

  const RfqHistoryProductItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(1.2),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.background,
        borderRadius: BorderRadius.circular(context.radius(12)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Row(
        children: [
          Container(
            height: context.wp(12),
            width: context.wp(12),
            decoration: BoxDecoration(
              color: context.appTheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(context.radius(10)),
            ),
            clipBehavior: Clip.antiAlias,
            child: product.thumbnail.trim().isEmpty
                ? Icon(
                    Icons.inventory_2_outlined,
                    size: context.sp(16),
                    color: context.appTheme.primary,
                  )
                : AppCachedImage(imageUrl: product.thumbnail),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textPrimary,
                  ),
                ),

                SizedBox(height: context.hp(0.2)),

                Text(
                  'Unit: ${product.unit}',
                  style: TextStyle(
                    fontSize: context.sp(11),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),
                if (product.realPrice > 0) ...[
                  SizedBox(height: context.hp(0.3)),
                  _priceLine(
                    context,
                    label: 'Price',
                    amount: product.realPrice,
                    emphasize: true,
                  ),
                ],
                if (product.mrp > 0 && product.mrp != product.realPrice) ...[
                  SizedBox(height: context.hp(0.15)),
                  Text(
                    'MRP ₹${product.mrp.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w600,
                      decoration: product.mrp > product.realPrice
                          ? TextDecoration.lineThrough
                          : null,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
                if (product.availabilityLabel != null) ...[
                  SizedBox(height: context.hp(0.2)),
                  Text(
                    product.availabilityLabel!,
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w600,
                      color: (product.availableStock ?? 0) <= 0
                          ? context.appTheme.error
                          : context.appTheme.textSecondary,
                    ),
                  ),
                ],
                if (product.adminQuotedAmount > 0) ...[
                  SizedBox(height: context.hp(0.2)),
                  _priceLine(
                    context,
                    label: 'Admin quoted',
                    amount: product.adminQuotedAmount,
                    emphasize: true,
                  ),
                ],
              ],
            ),
          ),

          SizedBox(width: context.wp(3)),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.quantity}',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.textPrimary,
                ),
              ),

              Text(
                product.unit,
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceLine(
    BuildContext context, {
    required String label,
    required double amount,
    bool emphasize = false,
  }) {
    return Text(
      '$label ₹${amount.toStringAsFixed(2)}',
      style: TextStyle(
        fontSize: context.sp(emphasize ? 12 : 11),
        fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
        color: emphasize
            ? context.appTheme.primary
            : context.appTheme.textSecondary,
      ),
    );
  }
}
