import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_vendor_tile.dart';

Widget discoverProductCard(BuildContext context, DiscoverProductModel product) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(26)),
      border: Border.all(color: const Color(0xFFE6E6E6)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(context.radius(18)),
              child: Image.asset(
                product.image,
                width: context.wp(16),
                height: context.wp(16),
                fit: BoxFit.cover,
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: context.hp(0.3)),

                  Text(
                    product.subtitle,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.blueGrey,
                    ),
                  ),

                  SizedBox(height: context.hp(0.5)),

                  Text(
                    '⭐ ${product.rating}  · ${product.vendors} vendors',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w500,
                      color: Colors.teal.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        SizedBox(height: context.hp(1)),

        Divider(color: const Color(0xFFE6E6E6), thickness: 0.5),

        ...product.suppliers.map((e) => discoverVendorTile(context, e)),
      ],
    ),
  );
}
