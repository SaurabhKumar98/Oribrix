import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget orderDeliveryCard(BuildContext context, LatestOrder? order) {
  return InkWell(
    onTap: () {
      context.push(AppRoutes.orderDetails, extra: order?.id ?? "HZ-88421");
    },
    child: Container(
      width: double.infinity,

      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(2),
      ),

      decoration: BoxDecoration(
        color: context.appTheme.white,

        borderRadius: BorderRadius.circular(context.radius(28)),

        border: Border.all(color: context.appTheme.border),

        boxShadow: [
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: context.wp(12),
            height: context.wp(12),

            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appTheme.primary,

              boxShadow: [
                BoxShadow(
                  color: context.appTheme.primary.withValues(alpha: 0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 0),
                ),
              ],
            ),

            child: Icon(
              Icons.local_shipping_outlined,
              color: context.appTheme.white,
              size: context.sp(24),
            ),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  order?.orderId ?? "Order HZ-88421",

                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize: context.sp(17),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                    height: 1,
                  ),
                ),

                SizedBox(height: context.hp(0.8)),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3.2),
                    vertical: context.hp(0.55),
                  ),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.radius(50)),

                    gradient: LinearGradient(
                      colors: [
                        Colors.orangeAccent.withValues(alpha: 0.18),

                        Colors.orangeAccent.withValues(alpha: 0.10),
                      ],
                    ),
                  ),

                  child: Text(
                    order?.status ?? "Out for delivery",

                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w700,
                      color: Colors.orange,
                    ),
                  ),
                ),

                if ((order?.driverName ?? '').trim().isNotEmpty) ...[
                  SizedBox(height: context.hp(0.8)),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,

                        decoration: BoxDecoration(
                          color: context.appTheme.success,
                          shape: BoxShape.circle,
                        ),
                      ),

                      SizedBox(width: context.wp(2)),

                      Expanded(
                        child: Text(
                          order?.driverName ?? "Not Found",

                          maxLines: 1,

                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.bold,
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            width: context.wp(8),
            height: context.wp(8),

            decoration: BoxDecoration(
              color: context.appTheme.white,

              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 0),
                  color: context.appTheme.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),

            child: Icon(
              Icons.arrow_forward_ios_rounded,
              color: context.appTheme.primary,
              size: context.sp(15),
            ),
          ),
        ],
      ),
    ),
  );
}
