import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';

class ProductItemCard extends StatelessWidget {
  final OrderItemModel item;
  final String orderId;

  const ProductItemCard({super.key, required this.item, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.hp(1.8)),
      padding: EdgeInsets.all(context.wp(3)),
      decoration: BoxDecoration(
        color: context.appTheme.primary.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: context.wp(17),
                height: context.wp(17),
                decoration: BoxDecoration(
                  color: context.appTheme.background,
                  borderRadius: BorderRadius.circular(context.radius(14)),
                  border: Border.all(color: context.appTheme.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(context.radius(14)),
                  child: AppCachedImage(
                    imageUrl: item.productImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              if (item.isReturn) ...[
                SizedBox(height: context.hp(2)),

                SizedBox(
                  width: context.wp(17),
                  height: context.hp(4),
                  child: ElevatedButton(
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
                          'itemPrice': item.price,
                          'itemTotalAmount': item.totalAmount,
                          'refundAmount': item.refundAmount,
                        },
                      );

                      print("OrderId:${orderId}");
                      print("ItemId:${item.id}");
                      print("VendorProductId:${item.vendorProduct?.id}");
                      print("Name:${item.productName}");
                      print("Image:${item.productImage}");
                      print("quanitty:${item.quantity}");
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: context.appTheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.radius(10)),
                      ),
                    ),
                    child: Text(
                      'Return',
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                ),
              ],
          
            ],
          ),

          SizedBox(width: context.wp(3.5)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(context.wp(3)),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(context.radius(12)),
                    border: Border.all(
                      color: context.appTheme.primary.withValues(alpha: .2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w600,
                          color: context.appTheme.textPrimary,
                        ),
                      ),

                      SizedBox(height: context.hp(1)),

                      _priceRow(
                        context,
                        'Price',
                        '₹${item.price.toStringAsFixed(2)} × ${item.quantity}',
                      ),

                      SizedBox(height: context.hp(.7)),

                      _priceRow(
                        context,
                        item.priceType.contains('Inclusive')
                            ? 'Inclusive of GST (${item.gstPercentage}%)'
                            : 'GST (${item.gstPercentage}%)',
                        item.priceType.contains('Inclusive')
                            ? ''
                            : '₹${item.itemTax.toStringAsFixed(2)}',
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: context.hp(1)),
                        child: Divider(
                          color: context.appTheme.border,
                          thickness: 1,
                          height: 1,
                        ),
                      ),

                      _priceRow(
                        context,
                        'Total',
                        '₹${item.totalAmount.toStringAsFixed(2)}',
                        isTotal: true,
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

  Widget _priceRow(
    BuildContext context,
    String title,
    String value, {
    bool isTotal = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: context.sp(isTotal ? 12 : 11),
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w500,
              color: isTotal
                  ? context.appTheme.textPrimary
                  : context.appTheme.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: context.sp(isTotal ? 14 : 11),
            fontWeight: FontWeight.w600,
            color: isTotal
                ? context.appTheme.primary
                : context.appTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
