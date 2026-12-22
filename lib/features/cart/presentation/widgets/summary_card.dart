import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';

class _WaveTopClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const waveWidth = 14.0;
    const amp = 4.0;
    final path = Path()..moveTo(0, amp);
    double x = 0;
    while (x < size.width) {
      path.quadraticBezierTo(x + waveWidth / 4, 0, x + waveWidth / 2, amp);
      path.quadraticBezierTo(
        x + waveWidth * 3 / 4,
        amp * 2,
        x + waveWidth,
        amp,
      );
      x += waveWidth;
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Widget summaryCard(BuildContext context, CartState state) {
  final theme = context.appTheme;
  final cart = state.cart;

  if (cart == null) {
    return const SizedBox.shrink();
  }

  final accent = theme.navy;
  final totalDiscount = cart.cartDiscount;
  final expressQuote = state.shiprocketExpressSelected
      ? state.expressQuote
      : null;
  final delivery = expressQuote?.deliveryCharge ?? cart.deliveryCharges;
  final payable = expressQuote?.payableAmount ?? cart.payableAmount;
  final isFreeDelivery = expressQuote != null
      ? delivery <= 0
      : delivery <= 0 ||
            (cart.deliveryDetails?.isGlobalFreeDeliveryApplied ?? false);

  final productPrice = cart.cartSubTotal;
  final productGst = cart.cartTaxTotal;
  final hasExclusiveGst = productGst > 0;
  final gstIncluded = cart.cartTaxIncluded;

  final marketplaceFee = cart.cartPlatformFee;
  final gstOnMarketplaceFee = cart.cartGstOnServiceFee;

  final siteDiscount = cart.activeSiteOffer;
  final hasSiteOffer = siteDiscount != null && siteDiscount.hasDiscount;
  final siteOfferAmount = hasSiteOffer ? siteDiscount.discountAmount : 0.0;
  final siteOfferLabel = hasSiteOffer
      ? (siteDiscount.discountType.toUpperCase() == 'PERCENTAGE'
            ? 'Site offer (${siteDiscount.discountValue.toStringAsFixed(0)}%)'
            : 'Site offer')
      : 'Site offer';

  final voucherDiscount = (totalDiscount - siteOfferAmount) > 0
      ? totalDiscount - siteOfferAmount
      : 0.0;

  String money(double v) => '₹${v.toStringAsFixed(2)}';

  Widget row(
    String label,
    Widget value, {
    String? note,
    bool header = false,
    bool bold = false,
    bool showDivider = true,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: context.hp(1.2)),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: theme.border.withValues(alpha: 0.5),
                  width: 0.8,
                ),
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: context.sp(header || bold ? 14 : 13),
                    fontWeight: header || bold
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: theme.textPrimary,
                  ),
                ),
                if (note != null) ...[
                  SizedBox(height: context.hp(0.2)),
                  Text(
                    note,
                    style: TextStyle(
                      fontSize: context.sp(10.5),
                      fontWeight: FontWeight.w500,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          value,
        ],
      ),
    );
  }

  Widget valueText(String text, {Color? color, bool bold = false}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: context.sp(bold ? 15 : 13),
        fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
        color: color ?? theme.textPrimary,
      ),
    );
  }

  String savingsSubtitle() {
    if (hasSiteOffer && voucherDiscount > 0) {
      return 'Includes site offer and applied voucher';
    }
    if (hasSiteOffer) {
      return 'Includes savings from your site offer';
    }
    return 'Includes savings from your applied voucher';
  }

  return Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: theme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      boxShadow: [
        BoxShadow(
          color: theme.black.withValues(alpha: 0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
          child: Column(
            children: [
              row(
                'Order line item',
                valueText('Amount', bold: true),
                header: true,
              ),
              row(
                'Product price',
                valueText(money(productPrice)),
                note: !hasExclusiveGst && gstIncluded > 0
                    ? 'Includes ${money(gstIncluded)} GST'
                    : null,
              ),
              if (hasExclusiveGst)
                row('GST on product', valueText(money(productGst))),
              row('Marketplace fee', valueText(money(marketplaceFee))),
              row(
                'Delivery charges',
                isFreeDelivery
                    ? valueText('FREE', color: accent, bold: true)
                    : valueText(money(delivery)),
              ),
              row(
                'GST on marketplace fee',
                valueText(money(gstOnMarketplaceFee)),
              ),
              if (hasSiteOffer && siteOfferAmount > 0)
                row(
                  siteOfferLabel,
                  valueText('-${money(siteOfferAmount)}', color: theme.success),
                ),
              if (voucherDiscount > 0)
                row(
                  'Voucher discount',
                  valueText('-${money(voucherDiscount)}', color: theme.success),
                ),
              row(
                'Total payable',
                valueText(money(payable), bold: true),
                bold: true,
                showDivider: false,
              ),
            ],
          ),
        ),
        if (totalDiscount > 0) ...[
          SizedBox(height: context.hp(0.6)),
          ClipPath(
            clipper: _WaveTopClipper(),
            child: Container(
              width: double.infinity,
              color: accent,
              padding: EdgeInsets.fromLTRB(
                context.wp(4),
                context.hp(2),
                context.wp(4),
                context.hp(1.6),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your total savings',
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: context.hp(0.3)),
                        Text(
                          savingsSubtitle(),
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    money(totalDiscount),
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
