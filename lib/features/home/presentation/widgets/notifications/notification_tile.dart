import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/services/notifications/notification_constants.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/features/home/domain/models/notifications/notifications_response_model.dart';

Widget notificationTile(BuildContext context, NotificationItem item) {
  return Container(
    margin: EdgeInsets.only(bottom: context.hp(1.5)),
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.black.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _notificationIcon(context, item.notificationType),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(16),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      ),

                      SizedBox(width: context.wp(2)),

                      Text(
                        DateFormatter.formatTimeAgo(item.createdAt),
                        style: TextStyle(
                          fontSize: context.sp(11),
                          fontWeight: FontWeight.w600,
                          color: context.appTheme.primary,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(0.5)),

                  Text(
                    item.body,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w500,
                      height: 1.45,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        if (_notificationActionLabel(item) != null) ...[
          SizedBox(height: context.hp(1)),

          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              borderRadius: BorderRadius.circular(context.radius(24)),
              onTap: () {
                _handleNotificationNavigation(context, item);
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(3),
                  vertical: context.hp(0.75),
                ),
                decoration: BoxDecoration(
                  color: context.appTheme.primary,
                  borderRadius: BorderRadius.circular(context.radius(24)),
                ),
                child: Text(
                  _notificationActionLabel(item)!,
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

bool _opensRfqHistory(NotificationItem item) {
  if (item.redirectTo.trim().toUpperCase() == 'RFQ_HISTORY') return true;
  final type = item.notificationType.trim().toUpperCase();
  if (type == 'RFQ_APPROVED' || type == 'RFQ_REJECTED') return true;
  return type == 'ORDER_PLACED' && item.rfqId.trim().isNotEmpty;
}

void _handleNotificationNavigation(
  BuildContext context,
  NotificationItem item,
) {
  if (_opensRmcRequests(item)) {
    final leadId = item.leadId.trim();
    context.push(AppRoutes.rmcRequests, extra: leadId.isEmpty ? null : leadId);
    return;
  }

  if (_opensRfqHistory(item)) {
    context.push(AppRoutes.rfqHistory);
    return;
  }

  switch (item.notificationType) {
    case 'ORDER_PLACED':
    case 'ORDER_ACCEPTED':
    case 'ORDER_PACKED':
    case 'ORDER_SHIPPED':
    case 'OUT_FOR_DELIVERY':
      context.push(AppRoutes.orderTracking, extra: item.orderId);
      break;

    case 'ORDER_DELIVERED':
      context.push(AppRoutes.deliveredOrder, extra: item.orderId);
      break;

    case 'ORDER_CANCELLED':
      context.push(AppRoutes.orderDetails, extra: item.orderId);
      break;

    default:
      break;
  }
}

bool _opensRmcRequests(NotificationItem item) {
  return NotificationConstants.opensRmcRequests(
    type: item.notificationType,
    screen: item.screen,
    redirectTo: item.redirectTo,
  );
}

String? _notificationActionLabel(NotificationItem item) {
  if (_opensRmcRequests(item)) return 'View request';
  if (_opensRfqHistory(item)) return 'View RFQ';

  switch (item.notificationType) {
    case 'ORDER_PLACED':
    case 'ORDER_ACCEPTED':
    case 'ORDER_PACKED':
    case 'ORDER_SHIPPED':
    case 'OUT_FOR_DELIVERY':
    case 'ORDER_DELIVERED':
    case 'ORDER_CANCELLED':
      return item.orderId.isNotEmpty ? 'View Details' : null;
    default:
      return null;
  }
}

Widget _notificationIcon(BuildContext context, String notificationType) {
  IconData icon;
  Color backgroundColor;
  Color iconColor;

  switch (notificationType) {
    case 'ORDER_PLACED':
      icon = Icons.shopping_bag_outlined;
      backgroundColor = context.appTheme.primary.withValues(alpha: 0.10);
      iconColor = context.appTheme.primary;
      break;

    case 'ORDER_ACCEPTED':
      icon = Icons.check_circle_outline_rounded;
      backgroundColor = Colors.green.withValues(alpha: 0.10);
      iconColor = Colors.green;
      break;

    case 'ORDER_PACKED':
      icon = Icons.inventory_2_outlined;
      backgroundColor = Colors.orange.withValues(alpha: 0.10);
      iconColor = Colors.orange;
      break;

    case 'ORDER_SHIPPED':
      icon = Icons.local_shipping_outlined;
      backgroundColor = Colors.blue.withValues(alpha: 0.10);
      iconColor = Colors.blue;
      break;

    case 'OUT_FOR_DELIVERY':
      icon = Icons.delivery_dining_outlined;
      backgroundColor = Colors.deepPurple.withValues(alpha: 0.10);
      iconColor = Colors.deepPurple;
      break;

    case 'ORDER_DELIVERED':
      icon = Icons.task_alt_rounded;
      backgroundColor = Colors.green.withValues(alpha: 0.10);
      iconColor = Colors.green;
      break;

    case 'ORDER_CANCELLED':
      icon = Icons.cancel_outlined;
      backgroundColor = context.appTheme.error.withValues(alpha: 0.10);
      iconColor = context.appTheme.error;
      break;

    case 'RFQ_APPROVED':
      icon = Icons.request_quote_outlined;
      backgroundColor = Colors.green.withValues(alpha: 0.10);
      iconColor = Colors.green;
      break;

    case 'RFQ_REJECTED':
      icon = Icons.request_quote_outlined;
      backgroundColor = context.appTheme.error.withValues(alpha: 0.10);
      iconColor = context.appTheme.error;
      break;

    case 'RMC_LEAD_SUCCESS':
      icon = Icons.foundation_outlined;
      backgroundColor = context.appTheme.primary.withValues(alpha: 0.10);
      iconColor = context.appTheme.primary;
      break;

    default:
      icon = Icons.notifications_none_rounded;
      backgroundColor = context.appTheme.primary.withValues(alpha: 0.10);
      iconColor = context.appTheme.primary;
  }

  return Container(
    width: context.wp(12),
    height: context.wp(12),
    decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
    child: Icon(icon, size: context.sp(23), color: iconColor),
  );
}
