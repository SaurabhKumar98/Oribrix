import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

String _rawStatus(OrderModel order) => order.orderStatus;

String _statusKey(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');

bool _isCancelledStatus(String raw) {
  final key = _statusKey(raw);
  return key == 'CANCELLED' || key == 'CANCELED';
}

bool _isDeliveredStatus(String raw) => _statusKey(raw) == 'DELIVERED';

const _returnStatuses = {
  'RETURN_REQUESTED',
  'RETURN_APPROVED',
  'PICKUP_SCHEDULED',
  'PICKED_UP',
  'RETURN_RECEIVED',
  'RETURNED',
  'RETURN_ESCALATED',
  'RETURN_RESOLVED',
  'RETURN_REJECTED',
  'REFUNDED',
};

bool _isReturnStatus(String raw) => _returnStatuses.contains(_statusKey(raw));

String _prettyStatus(String raw) {
  final words = raw
      .trim()
      .toLowerCase()
      .split(RegExp(r'[_\s]+'))
      .where((w) => w.isNotEmpty)
      .toList();

  if (words.isEmpty) {
    return raw;
  }

  words[0] = words[0][0].toUpperCase() + words[0].substring(1);

  return words.join(' ');
}

Widget orderCard(BuildContext context, OrderModel order) {
  final theme = context.appTheme;

  final rawStatus = _rawStatus(order);

  final itemCount = order.items.length;
  final hasItemStatuses = order.items.any((i) => i.itemStatus.trim().isNotEmpty);
  final cancelledCount =
      order.items.where((i) => _isCancelledStatus(i.itemStatus)).length;
  final movingCount = order.items
      .where(
        (i) =>
            i.itemStatus.trim().isNotEmpty &&
            !_isCancelledStatus(i.itemStatus) &&
            !_isDeliveredStatus(i.itemStatus),
      )
      .length;

  final isCancelled = hasItemStatuses
      ? cancelledCount == itemCount && itemCount > 0
      : _isCancelledStatus(rawStatus) ||
          order.displayStatus.toLowerCase().trim() == 'cancelled';

  final hasReturn = _isReturnStatus(rawStatus) ||
      _isReturnStatus(order.displayStatus) ||
      order.items.any((item) => _isReturnStatus(item.itemStatus));

  final isDelivered = !isCancelled && !hasReturn &&
      (hasItemStatuses
          ? movingCount == 0 &&
              order.items.any((i) => _isDeliveredStatus(i.itemStatus))
          : _isDeliveredStatus(rawStatus) ||
              order.displayStatus.toLowerCase().trim() == 'delivered');

  final allDelivered = hasItemStatuses
      ? itemCount > 0 &&
          order.items.every((i) => _isDeliveredStatus(i.itemStatus))
      : _isDeliveredStatus(rawStatus) ||
          order.displayStatus.toLowerCase().trim() == 'delivered';

  final status = allDelivered ? 'Delivered' : '';

  final visibleItems = order.items.take(3).toList();
  final remaining = order.items.length - visibleItems.length;
  final statusFg = _statusTextColor(status);
  final statusBg = _statusBackgroundColor(status);

  void openDetails() {
    context.push(AppRoutes.orderDetails, extra: order.id);
  }

  void openAction() {
    if (hasReturn || !isDelivered) {
      context.push(AppRoutes.orderTracking, extra: order.id);
    } else {
      context.push(AppRoutes.deliveredOrder, extra: order.id);
    }
  }

  final radius = BorderRadius.circular(context.radius(22));

  return Container(
    decoration: BoxDecoration(
      color: theme.white,
      borderRadius: radius,
      border: Border.all(color: theme.border, width: 0.8),
      boxShadow: [
        BoxShadow(
          color: theme.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openDetails,
        child: Padding(
          padding: EdgeInsets.all(context.wp(4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: context.wp(11),
                    height: context.wp(11),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(context.radius(14)),
                    ),
                    child: Icon(
                      _statusIcon(status),
                      size: context.sp(20),
                      color: statusFg,
                    ),
                  ),
                  SizedBox(width: context.wp(3)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.orderId}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: FontWeight.w800,
                            color: theme.textPrimary,
                          ),
                        ),
                        SizedBox(height: context.hp(0.3)),
                        Text(
                          '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w500,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (allDelivered) ...[
                    SizedBox(width: context.wp(2)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(2.8),
                        vertical: context.hp(0.6),
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(context.radius(20)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusFg,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: context.wp(1.5)),
                          Text(
                            'Delivered',
                            style: TextStyle(
                              fontSize: context.sp(10.5),
                              fontWeight: FontWeight.w800,
                              color: statusFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: context.hp(1.6)),
              Container(height: 1, color: theme.border.withValues(alpha: 0.7)),
              SizedBox(height: context.hp(1.6)),
              for (int i = 0; i < visibleItems.length; i++) ...[
                _OrderItemRow(item: visibleItems[i]),
                if (i != visibleItems.length - 1)
                  SizedBox(height: context.hp(1.2)),
              ],
              if (remaining > 0) ...[
                SizedBox(height: context.hp(1.2)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(0.6),
                  ),
                  decoration: BoxDecoration(
                    color: theme.navy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(context.radius(20)),
                  ),
                  child: Text(
                    '+$remaining more ${remaining == 1 ? 'item' : 'items'}',
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w700,
                      color: theme.navy,
                    ),
                  ),
                ),
              ],
              if (cancelledCount > 0 && !isCancelled) ...[
                SizedBox(height: context.hp(1.2)),
                Text(
                  '$cancelledCount of $itemCount ${itemCount == 1 ? 'item' : 'items'} cancelled',
                  style: TextStyle(
                    fontSize: context.sp(11),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFD32F2F),
                  ),
                ),
              ],
              SizedBox(height: context.hp(1.6)),
              Container(height: 1, color: theme.border.withValues(alpha: 0.7)),
              SizedBox(height: context.hp(1.4)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total amount',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w600,
                      color: theme.textSecondary,
                    ),
                  ),
                  Text(
                    '₹${order.payableAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w800,
                      color: theme.textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.hp(1.6)),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: context.hp(5.6),
                      child: OutlinedButton(
                        onPressed: openDetails,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: theme.border),
                          foregroundColor: theme.textPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(30),
                            ),
                          ),
                        ),
                        child: Text(
                          'Details',
                          style: TextStyle(
                            fontSize: context.sp(12.5),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!isCancelled) ...[
                    SizedBox(width: context.wp(3)),
                    Expanded(
                      child: SizedBox(
                        height: context.hp(5.6),
                        child: ElevatedButton(
                          onPressed: openAction,
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor:
                                isDelivered ? theme.black : theme.navy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(30),
                              ),
                            ),
                          ),
                          child: Text(
                            isDelivered ? 'View Delivered' : 'Track Order',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(12.5),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _OrderItemRow extends StatelessWidget {
  final OrderItemModel item;
  const _OrderItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final imageUrl = item.productImage;
    final size = context.wp(13);
    final cache = (size * MediaQuery.devicePixelRatioOf(context)).round();

    final itemRaw = item.itemStatus.trim();
    final isItemCancelled = _isCancelledStatus(itemRaw);
    final badgeLabel = _prettyStatus(itemRaw);

    return Opacity(
      opacity: isItemCancelled ? 0.6 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(context.radius(14)),
              border: Border.all(color: theme.border, width: 0.8),
            ),
            clipBehavior: Clip.antiAlias,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    cacheWidth: cache,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.image_outlined,
                      size: context.sp(20),
                      color: theme.textSecondary,
                    ),
                  )
                : Icon(
                    Icons.image_outlined,
                    size: context.sp(20),
                    color: theme.textSecondary,
                  ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: theme.textPrimary,
                    decoration:
                        isItemCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                SizedBox(height: context.hp(0.4)),
                Row(
                  children: [
                    Text(
                      item.totalAmount > 0
                          ? 'Qty ${item.quantity} · ₹${item.totalAmount.toStringAsFixed(2)}'
                          : item.price > 0
                          ? 'Qty ${item.quantity} · ₹${item.price.toStringAsFixed(2)}'
                          : 'Qty ${item.quantity}',
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w500,
                        color: theme.textSecondary,
                      ),
                    ),
                    if (badgeLabel.isNotEmpty) ...[
                      SizedBox(width: context.wp(2)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.2),
                        ),
                        decoration: BoxDecoration(
                          color: _statusBackgroundColor(badgeLabel),
                          borderRadius:
                              BorderRadius.circular(context.radius(10)),
                        ),
                        child: Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: context.sp(9.5),
                            fontWeight: FontWeight.w800,
                            color: _statusTextColor(badgeLabel),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

IconData _statusIcon(String status) {
  final lower = status.toLowerCase().trim();

  if (lower.contains('return')) {
    return Icons.assignment_return_rounded;
  }

  switch (lower) {
    case 'delivered':
      return Icons.check_circle_rounded;
    case 'cancelled':
      return Icons.cancel_rounded;
    case 'partially cancelled':
      return Icons.remove_circle_outline_rounded;
    case 'shipped':
    case 'out for delivery':
      return Icons.local_shipping_rounded;
    case 'packed':
    case 'accepted':
      return Icons.inventory_2_rounded;
    default:
      return Icons.receipt_long_rounded;
  }
}

Color _statusBackgroundColor(String status) {
  final lower = status.toLowerCase().trim();

  if (lower.contains('return')) {
    return const Color(0xFFFFE9C7);
  }

  switch (lower) {
    case 'delivered':
      return const Color(0xFFDFF6E7);
    case 'cancelled':
    case 'partially cancelled':
      return const Color(0xFFFFE2E2);
    case 'shipped':
    case 'out for delivery':
      return const Color(0xFFDDEBFF);
    case 'packed':
    case 'accepted':
      return const Color(0xFFFFE9C7);
    case 'pending':
    case 'placed':
    case 'order placed':
      return const Color(0xFFEDE4FF);
    default:
      return const Color(0xFFEEEFF2);
  }
}

Color _statusTextColor(String status) {
  final lower = status.toLowerCase().trim();

  if (lower.contains('return')) {
    return const Color(0xFFB76500);
  }

  switch (lower) {
    case 'delivered':
      return const Color(0xFF16803A);
    case 'cancelled':
    case 'partially cancelled':
      return const Color(0xFFD32F2F);
    case 'shipped':
    case 'out for delivery':
      return const Color(0xFF1769AA);
    case 'packed':
    case 'accepted':
      return const Color(0xFFB76500);
    case 'pending':
    case 'placed':
    case 'order placed':
      return const Color(0xFF7048A8);
    default:
      return const Color(0xFF4B5563);
  }
}