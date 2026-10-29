import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';

void showPriceBreakdown(BuildContext context, CartItemModel item) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) {
      return Dialog(
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(horizontal: context.wp(8)),
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(context.wp(5)),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .15),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: context.appTheme.success.withValues(alpha: .12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: context.appTheme.success,
                      size: context.sp(20),
                    ),
                  ),

                  SizedBox(width: context.wp(3)),

                  Expanded(
                    child: Text(
                      item.priceType,
                      style: TextStyle(
                        fontSize: context.sp(17),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  InkWell(
                    borderRadius: BorderRadius.circular(100),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, size: context.sp(18)),
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(2.5)),

              _priceRow(
                context,
                "Product Price",
                "₹${(item.totalAmount - item.itemTax).toStringAsFixed(2)}",
              ),

              SizedBox(height: context.hp(1.2)),

              _priceRow(
                context,
                "GST (${item.gstPercentage}%)",
                "₹${item.itemTax.toStringAsFixed(2)}",
              ),

              SizedBox(height: context.hp(2)),

              Divider(color: Colors.grey.shade300, thickness: 1),

              SizedBox(height: context.hp(1.5)),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(4),
                  vertical: context.hp(1.5),
                ),
                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(context.radius(16)),
                ),
                child: _priceRow(
                  context,
                  "Total Amount",
                  "₹${item.totalAmount.toString()}",
                  isBold: true,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _priceRow(
  BuildContext context,
  String title,
  String value, {
  bool isBold = false,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ],
  );
}