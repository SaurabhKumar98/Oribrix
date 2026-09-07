import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_event.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_state.dart';

void cancelOrderSheet(
  BuildContext context, {
  required String orderId,
  required TrackingBloc trackingBloc,
}) {
  String? selectedReason;

  final reasons = [
    'Ordered by mistake',
    'Found a better price',
    'Delivery is taking too long',
    'Changed my mind',
    'Other',
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appTheme.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radius(25)),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(2),
                context.wp(5),
                context.hp(3),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: context.wp(12),
                      height: context.hp(.5),
                      decoration: BoxDecoration(
                        color: context.appTheme.border,
                        borderRadius: BorderRadius.circular(context.radius(10)),
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(2.5)),

                  Text(
                    'Cancel Order',
                    style: TextStyle(
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.w800,
                      color: context.appTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: context.hp(.8)),

                  Text(
                    'Please select a reason for cancelling your order.',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.hp(2.5)),

                  Text(
                    'Reason *',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: context.hp(.8)),

                  DropdownButtonFormField<String>(
                    initialValue: selectedReason,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: 'Select cancellation reason',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: context.wp(4),
                        vertical: context.hp(1.8),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.radius(14)),
                        borderSide: BorderSide(color: context.appTheme.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.radius(14)),
                        borderSide: BorderSide(color: context.appTheme.border),
                      ),
                    ),
                    items: reasons.map((reason) {
                      return DropdownMenuItem<String>(
                        value: reason,
                        child: Text(
                          reason,
                          style: TextStyle(
                            fontSize: context.sp(14),
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedReason = value;
                      });
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  BlocBuilder<TrackingBloc, TrackingState>(
                    bloc: trackingBloc,
                    buildWhen: (previous, current) =>
                        previous.isCancelling != current.isCancelling,
                    builder: (context, state) {
                      return SizedBox(
                        width: double.infinity,
                        height: context.hp(6),
                        child: ElevatedButton(
                          onPressed:
                              selectedReason == null || state.isCancelling
                              ? null
                              : () {
                                  trackingBloc.add(
                                    CancelOrder(
                                      orderId: orderId,
                                      reason: selectedReason!,
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.appTheme.error,
                            disabledBackgroundColor: context.appTheme.border,
                            foregroundColor: context.appTheme.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                context.radius(15),
                              ),
                            ),
                          ),
                          child: state.isCancelling
                              ? SizedBox(
                                  height: context.sp(22),
                                  width: context.sp(22),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: context.appTheme.white,
                                  ),
                                )
                              : Text(
                                  'Confirm Cancellation',
                                  style: TextStyle(
                                    fontSize: context.sp(15),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      );
                    },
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
