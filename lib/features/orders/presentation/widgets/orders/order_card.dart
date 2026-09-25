import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

Widget orderCard(BuildContext context, OrderModel order) {
  final visibleItems = order.items.take(3).toList();
  final remainingItems = order.items.length - visibleItems.length;

  return Container(
    margin: EdgeInsets.only(bottom: context.hp(1.8)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      border: Border.all(color: context.appTheme.border),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.6),
          ),
          decoration: BoxDecoration(
            gradient: _isActiveOrder(order.displayStatus)
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      context.appTheme.primary,
                      context.appTheme.primary.withValues(alpha: 0.75),
                    ],
                  ),
            color: _isActiveOrder(order.displayStatus)
                ? context.appTheme.black
                : null,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(context.radius(20)),
              topRight: Radius.circular(context.radius(20)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order #${order.orderId}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.appTheme.white,
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: context.hp(1.2)),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3),
                      vertical: context.hp(0.5),
                    ),
                    decoration: BoxDecoration(
                      color: context.appTheme.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(context.radius(15)),
                      border: Border.all(
                        color: context.appTheme.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Text(
                      'Total : ₹${order.payableAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: context.appTheme.white.withValues(alpha: 0.8),
                        fontSize: context.sp(10),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3),
                      vertical: context.hp(0.5),
                    ),
                    decoration: BoxDecoration(
                      color: _statusBackgroundColor(order.displayStatus),
                      borderRadius: BorderRadius.circular(context.radius(15)),
                    ),
                    child: Text(
                      order.displayStatus,
                      style: TextStyle(
                        color: _statusTextColor(order.displayStatus),
                        fontSize: context.sp(10),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Items',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.black,
                    ),
                  ),
                  SizedBox(width: context.wp(1.5)),
                  Text(
                    '(${order.items.length})',
                    style: TextStyle(
                      fontSize: context.sp(10),
                      color: context.appTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(1)),
              ...visibleItems.map(
                (item) => Padding(
                  padding: EdgeInsets.only(bottom: context.hp(0.7)),
                  child: _buildOrderItem(context, item),
                ),
              ),
              if (remainingItems > 0)
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      context.push(AppRoutes.orderDetails, extra: order.id);
                    },
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: context.hp(0.25),
                        bottom: context.hp(0.25),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View $remainingItems more',
                            style: TextStyle(
                              fontSize: context.sp(11.5),
                              color: context.appTheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              SizedBox(height: context.hp(0.5)),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        context.push(AppRoutes.orderDetails, extra: order.id);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: context.hp(1.35),
                        ),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(20),
                          ),
                        ),
                      ),
                      child: Text(
                        'Details',
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: context.wp(2.5)),
                  if (order.displayStatus.toLowerCase() != 'cancelled')
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (order.displayStatus.toLowerCase() ==
                              'delivered') {
                            context.push(
                              AppRoutes.deliveredOrder,
                              extra: order.id,
                            );
                          } else {
                            context.push(
                              AppRoutes.orderTracking,
                              extra: order.id,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              order.displayStatus.toLowerCase() == 'delivered'
                              ? context.appTheme.black
                              : context.appTheme.primary,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: context.hp(1.35),
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(20),
                            ),
                          ),
                        ),
                        child: Text(
                          order.displayStatus.toLowerCase() == 'delivered'
                              ? 'View Delivered'
                              : 'Track Order',
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildOrderItem(BuildContext context, dynamic item) {
  final imageUrl = item.productImage?.toString() ?? '';

  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        width: context.wp(10),
        height: context.wp(10),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(context.radius(15)),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: imageUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(context.radius(10)),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Icon(
                      Icons.image_outlined,
                      size: context.sp(15),
                      color: Colors.grey.shade400,
                    );
                  },
                ),
              )
            : Icon(
                Icons.image_outlined,
                size: context.sp(17),
                color: Colors.grey.shade400,
              ),
      ),

      SizedBox(width: context.wp(2)),

      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(10),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ),
            SizedBox(width: context.wp(2)),
            Text(
              'x ${item.quantity}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(10),
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Color _statusBackgroundColor(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return const Color(0xFFDFF6E7);

    case 'cancelled':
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
      return Colors.grey.shade200;
  }
}

Color _statusTextColor(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return const Color(0xFF16803A);

    case 'cancelled':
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
      return Colors.grey.shade700;
  }
}

bool _isActiveOrder(String status) {
  switch (status.toLowerCase().trim()) {
    case 'pending':
    case 'placed':
    case 'order placed':
    case 'accepted':
    case 'packed':
    case 'shipped':
    case 'out for delivery':
      return true;

    case 'delivered':
    case 'cancelled':
      return false;

    default:
      return true;
  }
}

// Widget _buildAddressCard(BuildContext context, String? address) {
//   return Container(
//     width: double.infinity,
//     padding: EdgeInsets.symmetric(
//       horizontal: context.wp(3),
//       vertical: context.hp(1),
//     ),
//     decoration: BoxDecoration(
//       color: context.appTheme.primary.withValues(alpha: 0.15),
//       borderRadius: BorderRadius.circular(context.radius(15)),
//     ),
//     child: Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: context.wp(9),
//           height: context.wp(9),
//           decoration: BoxDecoration(
//             color: context.appTheme.white,
//             borderRadius: BorderRadius.circular(context.radius(10)),
//           ),
//           child: Icon(
//             Icons.location_on_outlined,
//             size: context.sp(17),
//             color: context.appTheme.error.withValues(alpha: 0.87),
//           ),
//         ),
//         SizedBox(width: context.wp(2.5)),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 address?.isNotEmpty == true
//                     ? address!
//                     : 'Address not available',
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   fontSize: context.sp(11),
//                   color: context.appTheme.black.withValues(alpha: 0.8),
//                   fontWeight: FontWeight.w600,
//                   height: 1.35,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }
