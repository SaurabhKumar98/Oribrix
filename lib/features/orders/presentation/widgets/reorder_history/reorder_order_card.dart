import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_event.dart';
import 'package:housizy/features/orders/presentation/widgets/reorder_history/order_action_button.dart';

Color _statusColor(BuildContext context, String status) {
  final theme = context.appTheme;
  final s = status.toLowerCase();

  if (s.contains('cancel') || s.contains('reject') || s.contains('fail')) {
    return theme.error;
  }

  if (s.contains('deliver') || s.contains('complete')) {
    return theme.success;
  }

  return theme.warning;
}

Widget reorderOrderCard(
  BuildContext context,
  OrderModel order,
  bool isLoading,
) {
  final theme = context.appTheme;

  final itemNames = order.items
      .map((item) => item.productName)
      .where((name) => name.trim().isNotEmpty)
      .toList();

  const maxVisible = 3;
  final visible = itemNames.take(maxVisible).toList();
  final remaining = itemNames.length - visible.length;
  final status = order.displayStatus.toString();
  final statusColor = _statusColor(context, status);
  final itemCount = order.items.length;
debugOrderStatus('LIST', order);
debugOrderStatus('DETAILS', order);
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: theme.white,
      borderRadius: BorderRadius.circular(context.radius(18)),
      border: Border.all(color: theme.border, width: 0.8),
      boxShadow: [
        BoxShadow(
          offset: const Offset(0, 4),
          blurRadius: 12,
          color: Colors.black.withValues(alpha: 0.04),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1.6),
            context.wp(4),
            context.hp(1.2),
          ),
          child: Row(
            children: [
              Container(
                width: context.wp(11),
                height: context.wp(11),
                decoration: BoxDecoration(
                  color: theme.navy.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(context.radius(12)),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: context.sp(22),
                  color: theme.navy,
                ),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.orderId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.hp(0.3)),
                    Text(
                      '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w500,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.wp(2)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(2.6),
                  vertical: context.hp(0.5),
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(context.radius(30)),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: context.sp(10.5),
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3),
              vertical: context.hp(1.1),
            ),
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(context.radius(12)),
            ),
            child: itemNames.isEmpty
                ? Text(
                    'No items available',
                    style: TextStyle(
                      fontSize: context.sp(12.5),
                      color: theme.textSecondary,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int i = 0; i < visible.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: i == visible.length - 1 && remaining == 0
                                ? 0
                                : context.hp(0.6),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: theme.navy,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: context.wp(2.2)),
                              Expanded(
                                child: Text(
                                  visible[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: context.sp(12.5),
                                    fontWeight: FontWeight.w600,
                                    color: theme.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (remaining > 0)
                        Text(
                          '+$remaining more ${remaining == 1 ? 'item' : 'items'}',
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w700,
                            color: theme.navy,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1.4),
            context.wp(4),
            0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Total paid',
                style: TextStyle(
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w500,
                  color: theme.textSecondary,
                ),
              ),
              Text(
                '₹${order.payableAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: context.sp(17),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1.4),
            context.wp(4),
            context.hp(1.6),
          ),
          child: Row(
            children: [
              Expanded(
                child: orderActionButton(
                  context,
                  text: 'Details',
                  isPrimary: false,
                  onTap: () {
                    context.push(AppRoutes.orderDetails, extra: order.id);
                  },
                ),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: orderActionButton(
                  context,
                  text: 'Reorder',
                  isPrimary: true,
                  onTap: () {
                    context.read<ReorderHistoryBloc>().add(ReOrder(order.id));
                  },
                  isLoading: isLoading,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}


final Set<String> _printedLines = <String>{};

dynamic _try(dynamic Function() getter) {
  try {
    return getter();
  } catch (_) {
    return null;
  }
}

void debugOrderStatus(String tag, dynamic order) {
  if (!kDebugMode || order == null) return;

  final id = _try(() => order.orderId) ?? _try(() => order.id);

  final fields = <String, dynamic>{
    'displayStatus': _try(() => order.displayStatus),
    'status': _try(() => order.status),
    'orderStatus': _try(() => order.orderStatus),
    'paymentStatus': _try(() => order.paymentStatus),
    'isCancelled': _try(() => order.isCancelled),
    'cancelledAt': _try(() => order.cancelledAt),
  };

  final items = _try(() => order.items);
  final itemStatuses = items is List
      ? items
            .map((i) => _try(() => i.itemStatus) ?? _try(() => i.status))
            .toList()
      : null;

  final shown = fields.entries
      .where((e) => e.value != null)
      .map((e) => '${e.key}=${e.value}')
      .join(' | ');

  final line =
      '[ORDER_STATUS][$tag] id=$id type=${order.runtimeType} '
      '$shown | itemStatuses=$itemStatuses';

  if (_printedLines.add(line)) {
    debugPrint(line);
  }
}