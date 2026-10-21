import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';

Future<void> showSiteOfferDialog(
  BuildContext context,
  SiteDiscountModel offer,
) {
  final theme = context.appTheme;

  return showDialog(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radius(20)),
      ),
      backgroundColor: theme.white,
      child: Padding(
        padding: EdgeInsets.all(context.wp(5)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(context.wp(3.5)),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.success.withValues(alpha: 0.12),
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: theme.success,
                size: context.sp(40),
              ),
            ),
            SizedBox(height: context.hp(1.6)),
            Text(
              'Offer applied successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(17),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.8)),
            Text(
              '${offer.label} applied for ${offer.siteName}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
              ),
            ),
            SizedBox(height: context.hp(1.4)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(0.9),
              ),
              decoration: BoxDecoration(
                color: theme.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(context.radius(12)),
              ),
              child: Text(
                'You save ₹${offer.discountAmount.toStringAsFixed(0)} on this order',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w700,
                  color: theme.success,
                ),
              ),
            ),
            SizedBox(height: context.hp(2)),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: theme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  'Great!',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}