import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_vendor_model.dart';

Widget discoverVendorTile(BuildContext context, DiscoverVendorModel vendor) {
  return InkWell(
    onTap: () {
      context.push(
        AppRoutes.productDetails,
        extra: {'productName': vendor.name},
      );
    },
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: context.hp(1)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      vendor.name,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: context.hp(0.4)),

                Text(
                  '⭐ ${vendor.rating} · ${vendor.eta} · ${vendor.stock}',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w500,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
          ),

          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${vendor.price}/bag',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF11A8FD),
                    ),
                  ),

                  Text(
                    vendor.oldPrice,
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ),
              SizedBox(width: context.wp(3)),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: context.sp(16),
                color: Colors.grey.withValues(alpha: 0.6),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
