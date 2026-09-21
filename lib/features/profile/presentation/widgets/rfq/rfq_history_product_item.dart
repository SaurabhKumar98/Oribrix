import 'package:flutter/material.dart';

import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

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
            height: context.wp(10),
            width: context.wp(10),
            decoration: BoxDecoration(
              color: context.appTheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(context.radius(10)),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: context.sp(16),
              color: context.appTheme.primary,
            ),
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
}
