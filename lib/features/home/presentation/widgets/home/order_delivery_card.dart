import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Widget orderDeliveryCard(BuildContext context, LatestOrder? order) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(context.radius(2)),
      onTap: () {
        context.push(AppRoutes.orderTracking, extra: order?.id ?? "HZ-88421");
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(1.5),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFDDF5FF),
          borderRadius: BorderRadius.circular(context.radius(2)),
        ),
        child: Row(
          children: [
            Container(
              width: context.wp(13),
              height: context.wp(13),
              decoration: BoxDecoration(
                color: context.appTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_shipping_outlined,
                color: context.appTheme.white,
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
                    "Order #${order?.orderId ?? "Order HZ-88421"}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),


                  Text(
                    _getDeliveryText(order),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(10),
                      fontWeight: FontWeight.w600,
                      color: context.appTheme.primary,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: context.wp(2)),

            Icon(
              Icons.arrow_forward_rounded,
              size: context.sp(22),
              color: Colors.black87,
            ),
          ],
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
