import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_add_button.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/bulk_pricing_dialog.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';

Widget discoverProductCard(
  BuildContext context,
  DiscoverProductModel product, {
  int? itemCount,
  bool isQuantityLoading = false,
  VoidCallback? onTap,
  VoidCallback? onIncrement,
  VoidCallback? onDecrement,
}) {
  final hasBulkPricing = product.bulkPricing.isNotEmpty;
  final isBestSeller = product.isBestSeller;
  final isExpressDelivery = product.isExpressDelivery;

  final double rating = double.tryParse(product.rating) ?? 0.0;

  final currentItemCount = itemCount ?? product.itemCount;

  final bool isBulkUnlocked =
      hasBulkPricing &&
      product.bulkPricing.any((bulk) => currentItemCount >= bulk.minQty);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        height: context.hp(13.5),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radius(10)),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.primary.withValues(alpha: 0.1),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(context.radius(10)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppCachedImage(imageUrl: product.thumbnail, fit: BoxFit.cover),

              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [
                        context.appTheme.primary.withValues(alpha: 0.2),
                        context.appTheme.primary.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 0.80],
                    ),
                  ),
                ),
              ),

              if (hasBulkPricing || isBestSeller || isExpressDelivery)
                Positioned(
                  top: context.hp(0.7),
                  right: context.wp(1.5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasBulkPricing)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            showBulkPricingDialog(
                              context,
                              product,
                              quantitySelectorBloc: context
                                  .read<QuantitySelectorBloc>(),
                            );
                          },
                          child: _bulkBadge(
                            context,
                            isUnlocked: isBulkUnlocked,
                          ),
                        ),

                      if (hasBulkPricing && (isBestSeller || isExpressDelivery))
                        SizedBox(height: context.hp(0.45)),

                      if (isBestSeller)
                        _iconBadge(
                          context,
                          icon: Icons.local_fire_department_rounded,
                          iconColor: context.appTheme.warning,
                        ),

                      if (isBestSeller && isExpressDelivery)
                        SizedBox(height: context.hp(0.45)),

                      if (isExpressDelivery)
                        _iconBadge(
                          context,
                          icon: Icons.flash_on_rounded,
                          iconColor: Colors.orange,
                        ),
                    ],
                  ),
                ),

              Positioned(
                right: context.wp(1),
                bottom: context.hp(0.5),
                child: AppAddButton(
                  isLoading: isQuantityLoading,
                  icon: false,
                  itemCount: currentItemCount,
                  stockQuantity: product.stockQuantity,
                  enabled: !isQuantityLoading,
                  onTap: onTap,
                  onIncrement: onIncrement,
                  onDecrement: onDecrement,
                ),
              ),
            ],
          ),
        ),
      ),

      Padding(
        padding: EdgeInsets.only(
          top: context.hp(0.8),
          left: context.wp(0.5),
          right: context.wp(0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (rating > 0) ...[
                  Icon(
                    Icons.star_rounded,
                    size: context.sp(14),
                    color: Colors.amber,
                  ),
                  SizedBox(width: context.wp(0.6)),
                  Text(
                    rating.toStringAsFixed(
                      rating.truncateToDouble() == rating ? 0 : 1,
                    ),
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.textPrimary,
                    ),
                  ),
                ],

                SizedBox(width: context.wp(2)),

                Icon(
                  Icons.verified_rounded,
                  size: context.sp(12),
                  color: context.appTheme.primary,
                ),

                SizedBox(width: context.wp(0.7)),

                Expanded(
                  child: Text(
                    product.brandName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(10),
                      fontWeight: FontWeight.w600,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: context.hp(0.25)),

            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(10),
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(0.25)),

            product.sellingPrice.toString().length > 4
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹${product.sellingPrice}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(15.5),
                          fontWeight: FontWeight.bold,
                          color: context.appTheme.primary,
                        ),
                      ),
                      if (product.mrp != product.sellingPrice)
                        Text(
                          '₹${product.mrp}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textSecondary,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: context.appTheme.textSecondary,
                          ),
                        ),
                    ],
                  )
                : Row(
                    children: [
                      Text(
                        '₹${product.sellingPrice}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(15.5),
                          fontWeight: FontWeight.bold,
                          color: context.appTheme.primary,
                        ),
                      ),
                      SizedBox(width: context.wp(2)),
                      if (product.mrp != product.sellingPrice)
                        Text(
                          '₹${product.mrp}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textSecondary,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: context.appTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
          ],
        ),
      ),
    ],
  );
}

Widget _bulkBadge(BuildContext context, {required bool isUnlocked}) {
  return Container(
    height: context.hp(2.8),
    padding: EdgeInsets.symmetric(horizontal: context.wp(1.8)),
    decoration: BoxDecoration(
      color: isUnlocked
          ? Colors.green.shade600
          : context.appTheme.black.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(context.radius(7)),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.black.withValues(alpha: 0.18),
          blurRadius: 5,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isUnlocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
          size: context.sp(11),
          color: context.appTheme.white,
        ),
        SizedBox(width: context.wp(0.7)),
        Text(
          isUnlocked ? 'Bulk Unlocked' : 'Unlock Bulk',
          style: TextStyle(
            fontSize: context.sp(8.5),
            fontWeight: FontWeight.w600,
            color: context.appTheme.white,
          ),
        ),
        if (!isUnlocked) ...[
          SizedBox(width: context.wp(0.7)),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: context.sp(7),
            color: context.appTheme.white,
          ),
        ],
      ],
    ),
  );
}

Widget _iconBadge(
  BuildContext context, {
  required IconData icon,
  required Color iconColor,
}) {
  return Container(
    width: context.wp(4.5),
    height: context.wp(4.5),
    decoration: BoxDecoration(
      color: context.appTheme.black.withValues(alpha: 0.75),
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: context.appTheme.black.withValues(alpha: 0.15),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Icon(icon, size: context.sp(10), color: iconColor),
  );
}
