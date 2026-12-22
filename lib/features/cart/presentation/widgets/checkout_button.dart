import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/express_quote_model.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_bloc.dart';
import 'package:housizy/features/payment/presentation/widgets/razorpay_payment_handler.dart';

Widget checkoutButton(BuildContext context, CartState state) {
  final cartBloc = context.read<CartBloc>();

  final expressQuote = state.shiprocketExpressSelected
      ? state.expressQuote
      : null;
  final payableAmount =
      expressQuote?.payableAmount ?? state.cart?.cartTotal ?? 0;
  final cart = state.cart;
  final quotationCart = state.quotationRfqId.trim().isNotEmpty;
  final hasCartItemError =
      cart?.rfqExpiry?.isExpired == true ||
      (quotationCart && cart?.isAllItemsAvailable == false) ||
      (cart?.items.any(
            (item) => item.isRfqExpired || item.issueMessage.isNotEmpty,
          ) ??
          false);
  final hasCoupon = state.cart?.appliedCouponId != null;
  final isFullyCovered = hasCoupon && payableAmount <= 0;

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(3),
      vertical: context.hp(0.5),
    ),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(context.radius(15)),
      color: context.appTheme.white,
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Payable Amount",
                style: TextStyle(
                  fontSize: context.sp(11),
                  color: context.appTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: context.hp(0.2)),
              Text(
                "₹${payableAmount.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),

        SizedBox(
          height: context.hp(4.5),
          child: ElevatedButton(
            onPressed: state.placingOrder || hasCartItemError
                ? null
                : () {
                    if (isFullyCovered) {
                      _handlePayment(context, "VOUCHER", cartBloc);
                    } else {
                      _showPaymentMethodSheet(context, state, cartBloc);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              disabledBackgroundColor: context.appTheme.primary.withValues(
                alpha: 0.6,
              ),
              foregroundColor: context.appTheme.white,
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(5),
                vertical: context.hp(0.5),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radius(14)),
              ),
              elevation: 0,
            ),
            child: state.placingOrder
                ? SizedBox(
                    height: context.wp(4.5),
                    width: context.wp(4.5),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.appTheme.white,
                    ),
                  )
                : Text(
                    "Place Order",
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    ),
  );
}

void _showPaymentMethodSheet(
  BuildContext context,
  CartState state,
  CartBloc cartBloc,
) {
  String selectedPaymentMethod = "ONLINE";

  final expressQuote = state.shiprocketExpressSelected
      ? state.expressQuote
      : null;
  final bool isCODAvailable = expressQuote != null
      ? expressQuote.isCodAvailable
      : (state.cart?.isCodAvailable ?? false);
  final String? codUnavailableReason = expressQuote != null && !isCODAvailable
      ? expressQuote.codUnavailableReason
      : null;

  debugPrint("IsCOD Available: $isCODAvailable");

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: StatefulBuilder(
          builder: (sheetContext, setState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1.5),
                context.wp(5),
                context.hp(1.5),
              ),
              decoration: BoxDecoration(
                color: context.appTheme.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(context.radius(28)),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: context.wp(12),
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.appTheme.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(2.5)),

                  Text(
                    "Select Payment Method",
                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: context.hp(2)),
                  _paymentOption(
                    context: sheetContext,
                    title: "Pay Online",
                    subtitle: "UPI, Cards, Net Banking & more",
                    icon: Icons.payment,
                    value: "ONLINE",
                    selectedValue: selectedPaymentMethod,
                    onTap: () {
                      setState(() {
                        selectedPaymentMethod = "ONLINE";
                      });
                    },
                  ),

                  SizedBox(height: context.hp(1)),
                  isCODAvailable
                      ? _paymentOption(
                          context: sheetContext,
                          title: "Cash on Delivery",
                          subtitle: "Pay when your order is delivered",
                          icon: Icons.money,
                          value: "COD",
                          selectedValue: selectedPaymentMethod,
                          onTap: () {
                            setState(() {
                              selectedPaymentMethod = "COD";
                            });
                          },
                        )
                      : (codUnavailableReason != null &&
                            codUnavailableReason.isNotEmpty)
                      ? Text(
                          codUnavailableReason,
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.textSecondary,
                          ),
                        )
                      : const SizedBox(),

                  SizedBox(height: context.hp(2)),

                  SizedBox(
                    width: double.infinity,
                    height: context.hp(6),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();

                        _handlePayment(
                          context,
                          selectedPaymentMethod,
                          cartBloc,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.appTheme.primary,
                        foregroundColor: context.appTheme.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(15),
                          ),
                        ),
                      ),
                      child: Text(
                        selectedPaymentMethod == "ONLINE"
                            ? "Proceed to Pay"
                            : "Place Order",
                        style: TextStyle(
                          fontSize: context.sp(15),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

Widget _paymentOption({
  required BuildContext context,
  required String title,
  required String subtitle,
  required IconData icon,
  required String value,
  required String selectedValue,
  required VoidCallback onTap,
}) {
  final isSelected = value == selectedValue;

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(context.radius(15)),
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1),
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? context.appTheme.primary.withValues(alpha: 0.08)
            : context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(
          color: isSelected
              ? context.appTheme.primary
              : context.appTheme.border,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: context.wp(10),
            width: context.wp(10),
            decoration: BoxDecoration(
              color: isSelected
                  ? context.appTheme.primary.withValues(alpha: 0.15)
                  : context.appTheme.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isSelected
                  ? context.appTheme.primary
                  : context.appTheme.textSecondary,
            ),
          ),

          SizedBox(width: context.wp(3.5)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: context.hp(0.4)),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: context.sp(11),
                    color: context.appTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Radio<String>(
            value: value,
            groupValue: selectedValue,
            onChanged: (_) {
              onTap();
            },
            activeColor: context.appTheme.primary,
          ),
        ],
      ),
    ),
  );
}

void _handlePayment(
  BuildContext context,
  String paymentMethod,
  CartBloc cartBloc,
) {
  final current = cartBloc.state;
  final expressAvailable =
      current.cart?.items.any((item) => item.isExpressEligible) ?? false;
  final isExpress = expressAvailable && (current.cart?.isExpressOpted ?? false);
  // Express always gets a quote id before the order is posted. If the
  // stored id is missing, checkout requests a new quote instead of
  // placing a normal parcel.
  final isShiprocket =
      expressAvailable && (current.shiprocketExpressSelected || isExpress);
  final expectedDate = current.cart?.expectedDelivery?.toDate.trim() ?? '';
  final deliveryDate = !isShiprocket && expectedDate.isNotEmpty
      ? expectedDate
      : null;

  if (paymentMethod == "COD" || paymentMethod == "VOUCHER") {
    cartBloc.add(
      PlaceOrder(
        paymentMethod: paymentMethod,
        deliveryDate: deliveryDate,
        notes: "",
        shiprocketExpress: isShiprocket,
      ),
    );
    return;
  }

  if (isShiprocket) {
    cartBloc.add(
      const PrepareShiprocketExpressCheckout(paymentMethod: "ONLINE"),
    );
    return;
  }

  _startOnlinePayment(context, current, cartBloc, deliveryDate);
}

void startExpressOnlinePayment(BuildContext context) {
  final cartBloc = context.read<CartBloc>();
  final state = cartBloc.state;
  final quote = state.expressQuote;
  if (quote == null || !quote.available) return;
  _startOnlinePayment(context, state, cartBloc, null, expressQuote: quote);
}

Future<void> showUpdatedExpressTotalDialog(
  BuildContext context,
  ExpressCheckoutConfirmation confirmation,
) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final delivery = confirmation.deliveryCharge <= 0
          ? 'free'
          : '₹${confirmation.deliveryCharge.toStringAsFixed(2)}';
      return AlertDialog(
        title: const Text('Updated Express total'),
        content: Text(
          'Delivery is now $delivery. Your total is '
          '₹${confirmation.payableAmount.toStringAsFixed(2)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Review'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Continue'),
          ),
        ],
      );
    },
  );

  if (accepted != true || !context.mounted) return;

  final bloc = context.read<CartBloc>();
  if (confirmation.paymentMethod == 'ONLINE') {
    bloc.add(
      PrepareShiprocketExpressCheckout(
        paymentMethod: 'ONLINE',
        notes: confirmation.notes,
        acceptUpdatedQuote: true,
        acknowledgedQuoteId: confirmation.quoteId,
      ),
    );
    return;
  }

  bloc.add(
    PlaceOrder(
      paymentMethod: confirmation.paymentMethod,
      deliveryDate: confirmation.deliveryDate,
      notes: confirmation.notes,
      shiprocketExpress: true,
      acceptUpdatedQuote: true,
      acknowledgedQuoteId: confirmation.quoteId,
    ),
  );
}

void _startOnlinePayment(
  BuildContext context,
  CartState state,
  CartBloc cartBloc,
  String? deliveryDate, {
  ExpressQuoteModel? expressQuote,
}) {
  final razorpayBloc = sl<RazorpayBloc>();

  final addresses = state.cart?.addresses ?? [];
  final selectedAddress = addresses.isEmpty
      ? null
      : addresses.firstWhere((e) => e.isSelect, orElse: () => addresses.first);

  // Only send site when the selected address has one linked.
  final siteId = selectedAddress?.siteId;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return BlocProvider.value(
        value: razorpayBloc,
        child: RazorpayPaymentButton(
          amount: expressQuote?.payableAmount ?? state.cart?.cartTotal ?? 0,
          notes: "Online payment",
          isRFQorder: false,
          addressId: selectedAddress?.addressId,
          siteId: siteId,
          couponId: state.cart?.appliedCouponId,
          deliveryDate: expressQuote == null ? deliveryDate : null,
          deliveryMethod: expressQuote == null ? null : 'SHIPROCKET_EXPRESS',
          expressQuoteId: expressQuote?.quoteId,
          quotationRfqId: state.quotationRfqId.trim().isEmpty
              ? null
              : state.quotationRfqId.trim(),
        ),
      );
    },
  );
}
