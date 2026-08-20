import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/download_invoice_button.dart';

Widget invoiceCard(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String link,
}) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Row(
      children: [
        Container(
          width: context.wp(14),
          height: context.wp(14),
          decoration: BoxDecoration(
            color: context.appTheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.description_outlined,
            color: context.appTheme.primary,
            size: context.sp(24),
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: context.hp(0.3)),

              Text(
                subtitle,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),

        DownloadInvoiceButton(link: link, orderId: subtitle),
      ],
    ),
  );
}
