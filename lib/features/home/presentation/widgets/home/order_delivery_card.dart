import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

int _stepFor(String status) {
  final s = status.toUpperCase();
  if (s.contains('DELIVERED') || s.contains('COMPLETED')) return 4;
  if (s.contains('SHIP') || s.contains('TRANSIT') || s.contains('OUT')) {
    return 3;
  }
  if (s.contains('CONFIRM') || s.contains('PROCESS') || s.contains('PACK')) {
    return 2;
  }
  return 1;
}

String _statusText(LatestOrder? order) {
  final raw = (order?.status ?? '').trim();
  if (raw.isEmpty) return 'Arriving soon';
  return raw
      .replaceAll('_', ' ')
      .toLowerCase()
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

Widget orderDeliveryCard(BuildContext context, LatestOrder? order) {
  final theme = context.appTheme;
  final radius = BorderRadius.circular(context.radius(22));
  final step = _stepFor(order?.status ?? '');
  const labels = ['Placed', 'Packed', 'On way', 'Delivered'];

  return Padding(
    padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.navy,
            Color.lerp(theme.navy, Colors.black, 0.35)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.navy.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () =>
              context.push(AppRoutes.orderTracking, extra: order?.id ?? ''),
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
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_shipping_rounded,
                        color: Colors.white,
                        size: context.sp(20),
                      ),
                    ),
                    SizedBox(width: context.wp(3)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR LATEST ORDER',
                            style: TextStyle(
                              fontSize: context.sp(9),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                          SizedBox(height: context.hp(0.2)),
                          Text(
                            '#${order?.orderId ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(16),
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(2.8),
                        vertical: context.hp(0.5),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(context.radius(20)),
                      ),
                      child: Text(
                        _statusText(order),
                        style: TextStyle(
                          fontSize: context.sp(10),
                          fontWeight: FontWeight.w800,
                          color: theme.navy,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.hp(1.8)),
                Row(
                  children: List.generate(4, (i) {
                    final done = i < step;
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: i == 3 ? 0 : 4),
                        decoration: BoxDecoration(
                          color: done
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: context.hp(0.8)),
                Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: context.sp(9),
                            fontWeight: i == step - 1
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: Colors.white.withValues(
                              alpha: i < step ? 1 : 0.6,
                            ),
                          ),
                        ),
                      ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: context.sp(18),
                      color: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}