import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OrdersBloc(sl<OrdersRepository>())..add(OrderDetailsLoaded(orderId)),
      child: _OrderDetailsView(orderId),
    );
  }
}

class _OrderDetailsView extends StatelessWidget {
  final String orderId;
  const _OrderDetailsView(this.orderId);

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: theme.background,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          centerTitle: true,
          leading: Padding(
            padding: EdgeInsets.all(context.radius(10)),
            child: const AppBackButton(),
          ),
          title: Text(
            'Order Details',
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
        ),
        body: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            if (state.isLoading && state.orderDetails == null) {
              return const _DetailsSkeleton();
            }

            if (state.errorMessage != null) {
              return _MessageState(
                icon: Icons.error_outline_rounded,
                color: theme.error,
                title: 'Something went wrong',
                message: state.errorMessage!,
                actionLabel: 'Try again',
                onAction: () => context
                    .read<OrdersBloc>()
                    .add(OrderDetailsLoaded(orderId)),
              );
            }

            final dynamic order = state.orderDetails?.data;

            if (order == null) {
              return _MessageState(
                icon: Icons.receipt_long_rounded,
                color: theme.navy,
                title: 'No order found',
                message: 'We could not find the details for this order.',
              );
            }

            final sections = <Widget>[
              _SummaryCard(order: order, fallbackId: orderId),
              _AddressCard(order: order),
              _ItemsCard(order: order, orderId: orderId),
              _BillCard(order: order),
            ];

            return RefreshIndicator(
              color: theme.primary,
              backgroundColor: theme.background,
              onRefresh: () async {
                final bloc = context.read<OrdersBloc>();
                bloc.add(OrderDetailsLoaded(orderId));
                await bloc.stream.firstWhere((s) => !s.isLoading);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(1),
                  context.wp(4),
                  context.hp(4),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < sections.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == sections.length - 1 ? 0 : context.hp(2),
                        ),
                        child: _Reveal(delayMs: i * 70, child: sections[i]),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
    );
  }
}

dynamic _pick(List<dynamic Function()> getters) {
  for (final g in getters) {
    try {
      final v = g();
      if (v != null && v.toString().trim().isNotEmpty) return v;
    } catch (_) {}
  }
  return null;
}

double? _num(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().replaceAll(RegExp(r'[^0-9.\-]'), ''));
}

String _money(double v) => '₹${v.toStringAsFixed(2)}';

String _percent(double v) {
  if (v == v.roundToDouble()) return '${v.toInt()}%';
  return '${v.toStringAsFixed(2)}%';
}

double _productGst(OrderDetailsModel? order) {
  if (order == null) return 0;
  if (order.tax > 0) return order.tax;
  return order.items.fold<double>(0, (sum, item) => sum + item.itemTax);
}

String _date(dynamic v) {
  if (v == null) return '';
  DateTime? d;
  if (v is DateTime) {
    d = v;
  } else {
    d = DateTime.tryParse(v.toString());
  }
  if (d == null) return v.toString();
  d = d.toLocal();
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final min = d.minute.toString().padLeft(2, '0');
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${m[d.month - 1]} ${d.year}, $h:$min $ap';
}

/// "OUT_FOR_DELIVERY" -> "Out for delivery"
String _prettyStatus(String raw) {
  final words = raw
      .trim()
      .toLowerCase()
      .split(RegExp(r'[_\s]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return raw;
  words[0] = words[0][0].toUpperCase() + words[0].substring(1);
  return words.join(' ');
}

/// Raw item status (upper-case) from an item, '' when not available.
String _itemStatusRaw(dynamic item) {
  return _pick([() => item.itemStatus])?.toString().trim().toUpperCase() ?? '';
}

bool _isItemCancelled(dynamic item) => _itemStatusRaw(item) == 'CANCELLED';

IconData _statusIcon(String status) {
  final lower = status.toLowerCase().trim();
  if (lower.contains('return')) return Icons.assignment_return_rounded;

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

Color _statusBg(String status) {
  final lower = status.toLowerCase().trim();
  if (lower.contains('return')) return const Color(0xFFFFE9C7);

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

Color _statusFg(String status) {
  final lower = status.toLowerCase().trim();
  if (lower.contains('return')) return const Color(0xFFB76500);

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

BoxDecoration _cardDecoration(BuildContext context) {
  final theme = context.appTheme;
  return BoxDecoration(
    color: theme.white,
    borderRadius: BorderRadius.circular(context.radius(22)),
    border: Border.all(color: theme.border, width: 0.8),
    boxShadow: [
      BoxShadow(
        color: theme.black.withValues(alpha: 0.04),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

class _CardShell extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final Widget child;

  const _CardShell({
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4.5)),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: context.wp(9),
                height: context.wp(9),
                decoration: BoxDecoration(
                  color: theme.navy.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(context.radius(12)),
                ),
                child: Icon(icon, size: context.sp(18), color: theme.navy),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          SizedBox(height: context.hp(1.8)),
          child,
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final dynamic order;
  final String fallbackId;

  const _SummaryCard({required this.order, required this.fallbackId});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    final id = _pick([() => order.orderId, () => order.id])?.toString() ??
        fallbackId;

    final rawStatus = _pick([
          () => order.displayStatus,
          () => order.status,
          () => order.orderStatus,
        ])?.toString() ??
        '';

    final items = _pick([() => order.items]);
    final count = items is List ? items.length : null;
    final cancelledCount =
        items is List ? items.where(_isItemCancelled).length : 0;

    final itemList = items is List ? items : const [];
    final knownStatuses = itemList
        .map(_itemStatusRaw)
        .where((raw) => raw.isNotEmpty)
        .toList();
    final allDelivered = knownStatuses.isNotEmpty
        ? knownStatuses.length == itemList.length &&
            knownStatuses.every((raw) => raw == 'DELIVERED')
        : rawStatus.trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_') ==
            'DELIVERED';
    final status = allDelivered ? 'Delivered' : '';
    final isPartial = !allDelivered &&
        cancelledCount > 0 &&
        count != null &&
        cancelledCount < count;

    final date = _date(_pick([
      () => order.createdAt,
      () => order.orderDate,
      () => order.placedAt,
      () => order.date,
    ]));
    final payMethod = _pick([
      () => order.paymentMethod,
      () => order.paymentMode,
      () => order.payment?.method,
    ])?.toString();
    final payStatus = _pick([
      () => order.paymentStatus,
      () => order.payment?.status,
    ])?.toString();
    final billPayable = order is OrderDetailsModel
        ? order.billDetails?.totalPayable
        : null;
    final total = billPayable ??
        _num(_pick([
          () => order.payableAmount,
          () => order.totalAmount,
          () => order.grandTotal,
          () => order.total,
        ]));

    final fg = _statusFg(status);
    final bg = _statusBg(status);

    return Container(
      width: double.infinity,
      decoration: _cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.wp(4.5)),
            color: bg.withValues(alpha: 0.55),
            child: Row(
              children: [
                Container(
                  width: context.wp(13),
                  height: context.wp(13),
                  decoration: BoxDecoration(
                    color: theme.white,
                    borderRadius: BorderRadius.circular(context.radius(16)),
                  ),
                  child: Icon(_statusIcon(status),
                      size: context.sp(26), color: fg),
                ),
                SizedBox(width: context.wp(3.5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        allDelivered ? 'Delivered' : 'Order #$id',
                        style: TextStyle(
                          fontSize: context.sp(17),
                          fontWeight: FontWeight.w800,
                          color: allDelivered ? fg : theme.textPrimary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.4)),
                      Text(
                        isPartial
                            ? '$cancelledCount of $count ${count == 1 ? 'item' : 'items'} cancelled'
                            : (date.isEmpty ? 'Order #$id' : date),
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          fontWeight: FontWeight.w600,
                          color: fg.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(context.wp(4.5)),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Field(label: 'Order ID', value: '#$id'),
                    ),
                    if (total != null)
                      Expanded(
                        child: _Field(
                          label: 'Total amount',
                          value: _money(total),
                          strong: true,
                        ),
                      ),
                  ],
                ),
                if (payMethod != null || payStatus != null || count != null)
                  Padding(
                    padding: EdgeInsets.only(top: context.hp(1.6)),
                    child: Row(
                      children: [
                        if (payMethod != null)
                          Expanded(
                            child: _Field(label: 'Payment', value: payMethod),
                          ),
                        if (payStatus != null)
                          Expanded(
                            child: _Field(
                                label: 'Payment status', value: payStatus),
                          ),
                        if (payMethod == null && payStatus == null)
                          Expanded(
                            child: _Field(
                              label: 'Items',
                              value: '$count',
                            ),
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
}

class _Field extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const _Field({required this.label, required this.value, this.strong = false});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: context.sp(10.5),
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
          ),
        ),
        SizedBox(height: context.hp(0.4)),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: context.sp(strong ? 16 : 13),
            fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
            color: strong ? theme.navy : theme.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  final dynamic order;
  const _AddressCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final dynamic a = _pick([() => order.deliveryAddress]);
    if (a == null) return const SizedBox.shrink();

    final name = _pick([
      () => a.name,
      () => a.fullName,
      () => a.customerName,
    ])?.toString();
    final phone = _pick([
      () => a.phone,
      () => a.mobile,
      () => a.mobileNo,
      () => a.phoneNumber,
    ])?.toString();

    final parts = <String>[];
    for (final getters in <List<dynamic Function()>>[
      [() => a.addressLine1, () => a.address, () => a.line1, () => a.street],
      [() => a.addressLine2, () => a.line2, () => a.landmark],
      [() => a.city],
      [() => a.state],
      [() => a.pincode, () => a.pinCode, () => a.zip, () => a.postalCode],
    ]) {
      final v = _pick(getters)?.toString();
      if (v != null) parts.add(v);
    }

    String line = parts.join(', ');
    if (line.isEmpty) {
      final raw = a.toString();
      line = raw.startsWith('Instance of') ? 'Address not available' : raw;
    }

    return _CardShell(
      icon: Icons.location_on_rounded,
      title: 'Delivery address',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (name != null)
            Text(
              name,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
          if (name != null) SizedBox(height: context.hp(0.6)),
          Text(
            line,
            style: TextStyle(
              fontSize: context.sp(12.5),
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: theme.textSecondary,
            ),
          ),
          if (phone != null) ...[
            SizedBox(height: context.hp(1.2)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(0.7),
              ),
              decoration: BoxDecoration(
                color: theme.background,
                borderRadius: BorderRadius.circular(context.radius(20)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.call_rounded,
                      size: context.sp(14), color: theme.textSecondary),
                  SizedBox(width: context.wp(1.8)),
                  Text(
                    phone,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  final dynamic order;
  final String orderId;
  const _ItemsCard({required this.order, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final raw = _pick([() => order.items]);
    final items = raw is List ? raw : const [];
    if (items.isEmpty) return const SizedBox.shrink();

    final cancelledCount = items.where(_isItemCancelled).length;
    final allCancelled = cancelledCount == items.length;

    return _CardShell(
      icon: Icons.shopping_bag_rounded,
      title: 'Items',
      trailing: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(2.8),
          vertical: context.hp(0.5),
        ),
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: BorderRadius.circular(context.radius(20)),
        ),
        child: Text(
          '${items.length} ${items.length == 1 ? 'item' : 'items'}',
          style: TextStyle(
            fontSize: context.sp(11),
            fontWeight: FontWeight.w700,
            color: theme.textSecondary,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cancelledCount > 0 && !allCancelled) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(0.9),
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE2E2),
                borderRadius: BorderRadius.circular(context.radius(12)),
              ),
              child: Text(
                '$cancelledCount of ${items.length} ${items.length == 1 ? 'item' : 'items'} cancelled',
                style: TextStyle(
                  fontSize: context.sp(11.5),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFD32F2F),
                ),
              ),
            ),
            SizedBox(height: context.hp(1.4)),
          ],
          for (int i = 0; i < items.length; i++) ...[
            _ItemRow(
              item: items[i],
              orderId: orderId,
            ),
            if (i != items.length - 1)
              Padding(
                padding: EdgeInsets.symmetric(vertical: context.hp(1.4)),
                child: Container(
                  height: 1,
                  color: theme.border.withValues(alpha: 0.6),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final dynamic item;
  final String orderId;
  const _ItemRow({
    required this.item,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final name = _pick([() => item.productName, () => item.name])?.toString() ??
        'Product';
    final image =
        _pick([() => item.productImage, () => item.image])?.toString() ?? '';
    final qty = _num(_pick([() => item.quantity, () => item.qty])) ?? 1;
    final sellingPrice = _num(_pick([() => item.sellingPrice]));
    final unit = sellingPrice ?? _num(_pick([() => item.price]));
    final baseTotal = _num(_pick([() => item.baseTotal]));
    final lineTotal = baseTotal ?? _num(_pick([() => item.totalAmount]));
    final shownTotal = lineTotal ?? (unit != null && unit > 0 ? unit : null);
    final isRfqItem = _pick([() => item.isRfqItem]) == true;
    final rfqNumber = _pick([() => item.rfqNumber])?.toString().trim() ?? '';
    final priceLabel =
        _pick([() => item.productPriceLabel])?.toString().trim() ?? '';
    final rfqBadge = priceLabel.isNotEmpty ? priceLabel : 'RFQ Price';

    final gstPercentage =
        _num(_pick([() => item.gstPercentage, () => item.gst])) ?? 0;
    final itemTax = _num(_pick([
          () => item.itemTax,
          () => item.tax,
          () => item.gstAmount,
        ])) ??
        0;
    final priceType =
        _pick([() => item.priceType])?.toString().toLowerCase() ?? '';
    final gstInclusive = priceType.contains('inclusive');
    final gstLabel = gstPercentage > 0
        ? (gstInclusive
            ? 'Inclusive of GST (${_percent(gstPercentage)})'
            : 'GST (${_percent(gstPercentage)})')
        : 'GST';
    final showGst = gstPercentage > 0 || itemTax > 0;

    final itemRaw = _itemStatusRaw(item);
    final isCancelled = itemRaw == 'CANCELLED';
    final badgeLabel = _prettyStatus(itemRaw);

    final canReturn = item.isReturn == true && !isCancelled;

    final size = context.wp(17);
    final cache = (size * MediaQuery.devicePixelRatioOf(context)).round();

    return Opacity(
      opacity: isCancelled ? 0.6 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(context.radius(16)),
              border: Border.all(color: theme.border, width: 0.8),
            ),
            clipBehavior: Clip.antiAlias,
            child: image.isNotEmpty
                ? Image.network(
                    image,
                    fit: BoxFit.cover,
                    cacheWidth: cache,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.image_outlined,
                      size: context.sp(22),
                      color: theme.textSecondary,
                    ),
                  )
                : Icon(Icons.image_outlined,
                    size: context.sp(22), color: theme.textSecondary),
          ),
          SizedBox(width: context.wp(3.5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: theme.textPrimary,
                    decoration:
                        isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (isRfqItem) ...[
                  SizedBox(height: context.hp(0.5)),
                  Wrap(
                    spacing: context.wp(1.5),
                    runSpacing: context.hp(0.3),
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.2),
                        ),
                        decoration: BoxDecoration(
                          color: theme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            context.radius(8),
                          ),
                        ),
                        child: Text(
                          rfqBadge,
                          style: TextStyle(
                            fontSize: context.sp(10),
                            fontWeight: FontWeight.w800,
                            color: theme.primary,
                          ),
                        ),
                      ),
                      if (rfqNumber.isNotEmpty)
                        Text(
                          rfqNumber,
                          style: TextStyle(
                            fontSize: context.sp(10.5),
                            fontWeight: FontWeight.w700,
                            color: theme.primary,
                          ),
                        ),
                    ],
                  ),
                ],
                SizedBox(height: context.hp(0.6)),
                Text(
                  unit != null
                      ? '${qty.toStringAsFixed(0)} × ${_money(unit)}'
                      : 'Qty ${qty.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: context.sp(11.5),
                    fontWeight: FontWeight.w500,
                    color: theme.textSecondary,
                  ),
                ),
                if (showGst) ...[
                  SizedBox(height: context.hp(0.35)),
                  Text(
                    itemTax > 0 ? '$gstLabel · ${_money(itemTax)}' : gstLabel,
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w600,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
                if (badgeLabel.isNotEmpty) ...[
                  SizedBox(height: context.hp(0.6)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(2.2),
                      vertical: context.hp(0.25),
                    ),
                    decoration: BoxDecoration(
                      color: _statusBg(badgeLabel),
                      borderRadius: BorderRadius.circular(context.radius(10)),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: context.sp(10),
                        fontWeight: FontWeight.w800,
                        color: _statusFg(badgeLabel),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (shownTotal != null) ...[
            SizedBox(width: context.wp(2)),
            Text(
              _money(shownTotal),
              style: TextStyle(
                fontSize: context.sp(13.5),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
                decoration: isCancelled ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
          if (canReturn) ...[
            SizedBox(width: context.wp(2)),
            TextButton.icon(
              onPressed: () {
                context.push(
                  AppRoutes.returnClaim,
                  extra: {
                    'orderId': orderId,
                    'itemId': item.id,
                    'vendorProductId': item.vendorProduct?.id,
                    'productId': item.product?.id,
                    'productName': item.productName,
                    'productImage': item.productImage,
                    'quantity': item.quantity,
                    'itemPrice': unit ?? item.price,
                    'itemTotalAmount': shownTotal ?? item.totalAmount,
                    'refundAmount': item.refundAmount,
                  },
                );
              },
              icon: const Icon(
                Icons.keyboard_return_rounded,
                size: 16,
              ),
              label: const Text('Return'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(2),
                  vertical: context.hp(0.5),
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BillWaveTopClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const waveWidth = 14.0;
    const amp = 4.0;
    final path = Path()..moveTo(0, amp);
    double x = 0;
    while (x < size.width) {
      path.quadraticBezierTo(x + waveWidth / 4, 0, x + waveWidth / 2, amp);
      path.quadraticBezierTo(
        x + waveWidth * 3 / 4,
        amp * 2,
        x + waveWidth,
        amp,
      );
      x += waveWidth;
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BillCard extends StatelessWidget {
  final dynamic order;
  const _BillCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final accent = theme.navy;
    final OrderDetailsModel? typed =
        order is OrderDetailsModel ? order as OrderDetailsModel : null;
    final bill = typed?.billDetails;

    String money(double v) => '₹${v.toStringAsFixed(2)}';

    Widget valueText(String text, {Color? color, bool bold = false}) {
      return Text(
        text,
        style: TextStyle(
          fontSize: context.sp(bold ? 15 : 13),
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          color: color ?? theme.textPrimary,
        ),
      );
    }

    Widget row(
      String label,
      Widget value, {
      String? note,
      bool header = false,
      bool bold = false,
      bool showDivider = true,
    }) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: context.hp(1.2)),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: theme.border.withValues(alpha: 0.5),
                    width: 0.8,
                  ),
                )
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: context.sp(header || bold ? 14 : 13),
                      fontWeight:
                          header || bold ? FontWeight.w800 : FontWeight.w500,
                      color: theme.textPrimary,
                    ),
                  ),
                  if (note != null) ...[
                    SizedBox(height: context.hp(0.2)),
                    Text(
                      note,
                      style: TextStyle(
                        fontSize: context.sp(10.5),
                        fontWeight: FontWeight.w500,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            value,
          ],
        ),
      );
    }

    final List<Widget> lineRows = [];

    if (bill != null && bill.breakdown.isNotEmpty) {
      final hasProductGst = bill.breakdown.any((item) {
        final key = item.key.toLowerCase();
        final label = item.label.toLowerCase();
        if (key.contains('marketplace') || label.contains('marketplace')) {
          return false;
        }
        return key.contains('gst') ||
            key.contains('tax') ||
            label.contains('gst') ||
            label.contains('tax');
      });
      final productGst = _productGst(typed);
      final rows = <OrderBillBreakdownItemModel>[...bill.breakdown];
      if (!hasProductGst && productGst > 0) {
        final totalIndex = rows.indexWhere((item) => item.isTotal);
        final gstRow = OrderBillBreakdownItemModel(
          label: 'GST on product',
          key: 'tax',
          value: productGst,
          formattedValue: money(productGst),
          isFree: false,
          isTotal: false,
        );
        if (totalIndex >= 0) {
          rows.insert(totalIndex, gstRow);
        } else {
          rows.add(gstRow);
        }
      }

      final discountAmount = _orderDiscountAmount(typed, order, bill);
      final hasDiscountRow = rows.any(_isDiscountRow);
      if (!hasDiscountRow && discountAmount > 0) {
        final couponDiscount = typed?.couponDiscount ?? 0;
        final discountLabel = couponDiscount > 0 &&
                (typed?.couponCode.trim().isNotEmpty ?? false)
            ? 'Voucher discount (${typed!.couponCode})'
            : (bill.discount?.label.trim().isNotEmpty == true
                  ? bill.discount!.label.trim()
                  : 'Discount');
        final discountRow = OrderBillBreakdownItemModel(
          label: discountLabel,
          key: 'discount',
          value: -discountAmount.abs(),
          formattedValue: '-${money(discountAmount.abs())}',
          isFree: false,
          isTotal: false,
        );
        final totalIndex = rows.indexWhere((item) => item.isTotal);
        if (totalIndex >= 0) {
          rows.insert(totalIndex, discountRow);
        } else {
          rows.add(discountRow);
        }
      }

      _placeProductGstAboveDiscount(rows);

      final payable = bill.totalPayable;
      if (payable != null) {
        final totalIndex = rows.indexWhere((item) => item.isTotal);
        final totalRow = OrderBillBreakdownItemModel(
          label: totalIndex >= 0 && rows[totalIndex].label.trim().isNotEmpty
              ? rows[totalIndex].label
              : 'Total payable',
          key: totalIndex >= 0 ? rows[totalIndex].key : 'totalPayable',
          value: payable,
          formattedValue: money(payable),
          isFree: false,
          isTotal: true,
        );
        if (totalIndex >= 0) {
          rows[totalIndex] = totalRow;
        } else {
          rows.add(totalRow);
        }
      }

      for (var i = 0; i < rows.length; i++) {
        final item = rows[i];
        final isLast = i == rows.length - 1;
        final isDiscount = _isDiscountRow(item) || item.value < 0;
        final label = item.percentage != null && item.percentage! > 0
            ? '${item.label} (${item.percentage!.toStringAsFixed(0)}%)'
            : item.label;

        final Color? valueColor = item.isFree
            ? accent
            : isDiscount
            ? theme.success
            : null;

        final displayValue = item.isFree && item.formattedValue.trim().isNotEmpty
            ? item.formattedValue.trim()
            : isDiscount
            ? (item.formattedValue.trim().isNotEmpty
                  ? item.formattedValue.trim()
                  : '-${money(item.value.abs())}')
            : money(item.value);

        lineRows.add(
          row(
            label,
            valueText(
              displayValue,
              color: valueColor,
              bold: item.isTotal || item.isFree,
            ),
            bold: item.isTotal,
            showDivider: !isLast,
          ),
        );
      }
    } else {
      final productPrice = typed?.subTotal ??
          _num(_pick([
            () => order.subTotal,
            () => order.subtotal,
            () => order.itemsTotal,
          ])) ??
          0;
      final marketplaceFee = typed?.marketplaceFee ??
          _num(_pick([() => order.marketplaceFee])) ??
          0;
      final delivery = typed?.deliveryCharge ??
          _num(_pick([
            () => order.deliveryCharge,
            () => order.deliveryCharges,
          ])) ??
          0;
      final gstOnFee = typed?.gstOnMarketplaceFee ??
          _num(_pick([() => order.gstOnMarketplaceFee])) ??
          0;
      final tax = typed?.tax ??
          _num(_pick([() => order.tax, () => order.gst])) ??
          0;
      final discount = _orderDiscountAmount(typed, order, bill);
      final couponDiscount = typed?.couponDiscount ?? 0;
      final total = bill?.totalPayable ??
          typed?.payableAmount ??
          _num(_pick([
            () => order.payableAmount,
            () => order.totalAmount,
          ])) ??
          0;

      lineRows.addAll([
        row(
          bill?.productPriceLabel.trim().isNotEmpty == true
              ? bill!.productPriceLabel.trim()
              : 'Product price',
          valueText(money(productPrice)),
        ),
        if (tax > 0) row('GST on product', valueText(money(tax))),
        row('Marketplace fee', valueText(money(marketplaceFee))),
        row(
          'Delivery charges',
          delivery <= 0
              ? valueText('FREE', color: accent, bold: true)
              : valueText(money(delivery)),
        ),
        row('GST on marketplace fee', valueText(money(gstOnFee))),
        if (discount > 0)
          row(
            couponDiscount > 0 &&
                    (typed?.couponCode.trim().isNotEmpty ?? false)
                ? 'Voucher discount (${typed!.couponCode})'
                : 'Discount',
            valueText('-${money(discount)}', color: theme.success),
          ),
        row(
          'Total payable',
          valueText(money(total), bold: true),
          bold: true,
          showDivider: false,
        ),
      ]);
    }

    final totalSavings = _orderDiscountAmount(typed, order, bill);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        boxShadow: [
          BoxShadow(
            color: theme.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
            child: Column(
              children: [
                row(
                  'Order line item',
                  valueText('Amount', bold: true),
                  header: true,
                ),
                ...lineRows,
              ],
            ),
          ),
          if (totalSavings > 0) ...[
            SizedBox(height: context.hp(0.6)),
            ClipPath(
              clipper: _BillWaveTopClipper(),
              child: Container(
                width: double.infinity,
                color: accent,
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(2),
                  context.wp(4),
                  context.hp(1.6),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your total savings',
                            style: TextStyle(
                              fontSize: context.sp(15),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: context.hp(0.3)),
                          Text(
                            typed?.couponCode.trim().isNotEmpty == true
                                ? 'Includes savings from ${typed!.couponCode}'
                                : 'Includes savings on this order',
                            style: TextStyle(
                              fontSize: context.sp(11.5),
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      money(totalSavings),
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

double _orderDiscountAmount(
  OrderDetailsModel? typed,
  dynamic order,
  OrderBillDetailsModel? bill,
) {
  final billDiscount = bill?.discount?.amount ?? 0;
  if (billDiscount != 0) return billDiscount.abs();

  final orderDiscount = typed?.discount ??
      _num(_pick([
        () => order.discount,
        () => order.couponDiscount,
      ])) ??
      0;
  if (orderDiscount != 0) return orderDiscount.abs();

  final coupon = typed?.couponDiscount ?? 0;
  return coupon.abs();
}

bool _isProductGstRow(OrderBillBreakdownItemModel item) {
  final key = item.key.toLowerCase();
  final label = item.label.toLowerCase();
  if (key.contains('marketplace') || label.contains('marketplace')) {
    return false;
  }
  return key.contains('gst') ||
      key.contains('tax') ||
      label.contains('gst') ||
      label.contains('tax');
}

bool _isDiscountRow(OrderBillBreakdownItemModel item) {
  final key = item.key.toLowerCase();
  final label = item.label.toLowerCase();
  return key.contains('discount') || label.contains('discount');
}

void _placeProductGstAboveDiscount(List<OrderBillBreakdownItemModel> rows) {
  final gstIndex = rows.indexWhere(_isProductGstRow);
  final discountIndex = rows.indexWhere(_isDiscountRow);
  if (gstIndex < 0 || discountIndex < 0 || gstIndex < discountIndex) return;

  final gst = rows.removeAt(gstIndex);
  final insertAt = rows.indexWhere(_isDiscountRow);
  if (insertAt < 0) {
    rows.add(gst);
    return;
  }
  rows.insert(insertAt, gst);
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _MessageState({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(10)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.wp(22),
              height: context.wp(22),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: context.sp(38), color: color),
            ),
            SizedBox(height: context.hp(2.5)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(17),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.8)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w500,
                height: 1.4,
                color: theme.textSecondary,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: context.hp(2.5)),
              SizedBox(
                height: context.hp(5.6),
                child: ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: theme.navy,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: context.wp(10)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(30)),
                    ),
                  ),
                  child: Text(
                    actionLabel!,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Reveal extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const _Reveal({required this.child, this.delayMs = 0});

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(_a),
        child: widget.child,
      ),
    );
  }
}

class _DetailsSkeleton extends StatefulWidget {
  const _DetailsSkeleton();

  @override
  State<_DetailsSkeleton> createState() => _DetailsSkeletonState();
}

class _DetailsSkeletonState extends State<_DetailsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity =
      Tween<double>(begin: 0.45, end: 1).animate(
    CurvedAnimation(parent: _c, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _bar(BuildContext context, double w, double h, {double r = 8}) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: context.appTheme.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }

  Widget _card(BuildContext context, List<Widget> children) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: context.hp(2)),
      padding: EdgeInsets.all(context.wp(4.5)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(22)),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _productRow(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.hp(1.4)),
      child: Row(
        children: [
          _bar(context, context.wp(17), context.wp(17), r: 16),
          SizedBox(width: context.wp(3.5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(context, double.infinity, context.hp(1.5)),
                SizedBox(height: context.hp(0.8)),
                _bar(context, context.wp(20), context.hp(1.2)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          context.wp(4),
          context.hp(1),
          context.wp(4),
          0,
        ),
        children: [
          _card(context, [
            _bar(context, context.wp(40), context.hp(2)),
            SizedBox(height: context.hp(1.2)),
            _bar(context, context.wp(26), context.hp(1.3)),
            SizedBox(height: context.hp(2)),
            _bar(context, double.infinity, context.hp(1.6)),
          ]),
          _card(context, [
            _bar(context, context.wp(30), context.hp(1.6)),
            SizedBox(height: context.hp(1.4)),
            _bar(context, double.infinity, context.hp(1.3)),
            SizedBox(height: context.hp(0.8)),
            _bar(context, context.wp(50), context.hp(1.3)),
          ]),
          _card(context, [
            _bar(context, context.wp(24), context.hp(1.6)),
            SizedBox(height: context.hp(1.8)),
            _productRow(context),
            _productRow(context),
          ]),
          _card(context, [
            _bar(context, context.wp(30), context.hp(1.6)),
            SizedBox(height: context.hp(1.4)),
            _bar(context, double.infinity, context.hp(1.3)),
            SizedBox(height: context.hp(0.9)),
            _bar(context, double.infinity, context.hp(1.6)),
          ]),
        ],
      ),
    );
  }
}