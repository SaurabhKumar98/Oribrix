import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class DeliveryTile extends StatelessWidget {
  const DeliveryTile({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.2),
            offset: Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: context.wp(14),
            height: context.wp(14),
            decoration: BoxDecoration(
              color: context.appTheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child:  Icon(
              Icons.local_shipping_outlined,
              color: context.appTheme.primary,
            ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Delivers to Site B-12',
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.hp(0.3)),
                Text(
                  'ETA Today',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Change',
            style: TextStyle(
              color: context.appTheme.primary,
              fontWeight: FontWeight.w700,
              fontSize: context.sp(14),
            ),
          ),
        ],
      ),
    );
  }
}
