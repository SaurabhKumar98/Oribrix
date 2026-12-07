import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_bloc.dart';
import 'package:housizy/features/payment/presentation/widgets/razorpay_payment_handler.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';

void rfqPaymentMethodSheet(
  BuildContext context,
  RfqBloc rfqBloc,
  String rfqId,
  double amount,
) {
  String selectedPaymentMethod = 'ONLINE';

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true, // keeps the sheet clear of the status bar
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Container(
            padding: EdgeInsets.fromLTRB(
              sheetContext.wp(5),
              sheetContext.hp(1.5),
              sheetContext.wp(5),
              sheetContext.hp(1.5),
            ),
            decoration: BoxDecoration(
              color: sheetContext.appTheme.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(sheetContext.radius(28)),
              ),
            ),
            // SafeArea is inside the Container so the white background
            // still extends behind the system navigation bar.
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: sheetContext.wp(12),
                      height: sheetContext.hp(.5),
                      decoration: BoxDecoration(
                        color: sheetContext.appTheme.border,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),

                  SizedBox(height: sheetContext.hp(2.5)),

                  Text(
                    'Select Payment Method',
                    style: TextStyle(
                      fontSize: sheetContext.sp(15),
                      fontWeight: FontWeight.bold,
                      color: sheetContext.appTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: sheetContext.hp(2)),

                  _rfqPaymentOption(
                    context: sheetContext,
                    title: 'Pay Online',
                    subtitle: 'Pay securely using Razorpay',
                    icon: Icons.payment_rounded,
                    value: 'ONLINE',
                    selectedValue: selectedPaymentMethod,
                    onTap: () {
                      setSheetState(() {
                        selectedPaymentMethod = 'ONLINE';
                      });
                    },
                  ),

                  SizedBox(height: sheetContext.hp(1.2)),

                  _rfqPaymentOption(
                    context: sheetContext,
                    title: 'Cash on Delivery',
                    subtitle: 'Pay when your order is delivered',
                    icon: Icons.local_shipping_outlined,
                    value: 'COD',
                    selectedValue: selectedPaymentMethod,
                    onTap: () {
                      setSheetState(() {
                        selectedPaymentMethod = 'COD';
                      });
                    },
                  ),

                  SizedBox(height: sheetContext.hp(2.5)),

                  SizedBox(
                    width: double.infinity,
                    height: sheetContext.hp(6),
                    child: ElevatedButton(
                      onPressed: () {
                        final paymentMethod = selectedPaymentMethod;

                        Navigator.pop(sheetContext);

                        if (paymentMethod == 'COD') {
                          _placeRfqCodOrder(context, rfqBloc, rfqId);
                        } else {
                          _startRfqOnlinePayment(
                              context, rfqBloc, rfqId, amount);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: sheetContext.appTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            sheetContext.radius(15),
                          ),
                        ),
                      ),
                      child: Text(
                        selectedPaymentMethod == 'COD'
                            ? 'Place Order'
                            : 'Proceed to Pay',
                        style: TextStyle(
                          fontSize: sheetContext.sp(15),
                          fontWeight: FontWeight.w700,
                          color: sheetContext.appTheme.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _rfqPaymentOption({
  required BuildContext context,
  required String title,
  required String subtitle,
  required IconData icon,
  required String value,
  required String selectedValue,
  required VoidCallback onTap,
  bool enabled = true,
}) {
  final isSelected = selectedValue == value;

  return InkWell(
    onTap: enabled ? onTap : null,
    borderRadius: BorderRadius.circular(context.radius(16)),
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1),
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? context.appTheme.primary.withValues(alpha: .08)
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
            height: context.wp(11),
            width: context.wp(11),
            decoration: BoxDecoration(
              color: isSelected
                  ? context.appTheme.primary.withValues(alpha: .12)
                  : context.appTheme.background,
              borderRadius: BorderRadius.circular(context.radius(12)),
            ),
            child: Icon(
              icon,
              color: context.appTheme.primary,
              size: context.sp(18),
            ),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
                SizedBox(height: context.hp(.4)),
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

          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: isSelected
                ? context.appTheme.primary
                : context.appTheme.textSecondary,
          ),
        ],
      ),
    ),
  );
}

void _placeRfqCodOrder(BuildContext context, RfqBloc rfqBloc, String rfqId) {
  if (rfqId.trim().isEmpty) {
    AppToast.warning(context, 'RFQ ID is missing');
    return;
  }

  debugPrint('Placing COD order for RFQ: $rfqId');

  rfqBloc.add(RFQPlaceCODOrder(rfqId: rfqId));
}

void _startRfqOnlinePayment(
  BuildContext context,
  RfqBloc rfqBloc,
  String rfqId,
  double amount,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true, // keeps the sheet clear of the status bar
    backgroundColor: Colors.transparent,
    builder: (context) {
      return BlocProvider.value(
        value: sl<RazorpayBloc>(),
        child: Container(
          padding: EdgeInsets.only(top: context.hp(2), bottom: context.hp(3)),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(context.radius(28)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: RazorpayPaymentButton(
              amount: amount,
              notes: 'RFQ order',
              isRFQorder: true,
              rfqId: rfqId,
              onFinished: () {
                if (!rfqBloc.isClosed) {
                  rfqBloc.add(const RefreshRfqLists());
                }
              },
            ),
          ),
        ),
      );
    },
  );
}