import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget orderDeliveryCard(BuildContext context, LatestOrder? order) {
  final theme = context.appTheme;
  final radius = BorderRadius.circular(context.radius(20));

  return Padding(
    padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            theme.primary.withValues(alpha: 0.14),
            theme.primary.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(
          color: theme.primary.withValues(alpha: 0.18),
          width: 0.8,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            context.push(AppRoutes.orderTracking, extra: order?.id ?? '');
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: context.wp(12.5),
                  height: context.wp(12.5),
                  decoration: BoxDecoration(
                    color: theme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.local_shipping_rounded,
                    color: theme.white,
                    size: context.sp(22),
                  ),
                ),
                SizedBox(width: context.wp(3.5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Your latest order',
                        style: TextStyle(
                          fontSize: context.sp(10),
                          fontWeight: FontWeight.w600,
                          color: theme.textSecondary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.2)),
                      Text(
                        'Order #${order?.orderId ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w800,
                          color: theme.textPrimary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.6)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2.5),
                          vertical: context.hp(0.3),
                        ),
                        decoration: BoxDecoration(
                          color: theme.primary.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(context.radius(20)),
                        ),
                        child: Text(
                          _getDeliveryText(order),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(10),
                            fontWeight: FontWeight.w800,
                            color: theme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: context.wp(2)),
                Container(
                  width: context.wp(9),
                  height: context.wp(9),
                  decoration: BoxDecoration(
                    color: theme.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.border, width: 0.8),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: context.sp(18),
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String _getDeliveryText(LatestOrder? order) {
  final status = (order?.status ?? '').trim();

  if (status.isNotEmpty) {
    return status;
  }

  return 'Arriving soon';
}