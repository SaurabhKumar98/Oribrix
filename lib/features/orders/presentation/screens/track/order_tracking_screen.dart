import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_event.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_state.dart';
import 'package:housizy/features/orders/presentation/widgets/track/cancel_order_bottomsheet.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          TrackingBloc(sl<TrackingRepository>())
            ..add(TrackingLoaded(widget.orderId)),

      child: _OrderTrackingView(orderId: widget.orderId),
    );
  }
}

class _OrderTrackingView extends StatelessWidget {
  final String orderId;

  const _OrderTrackingView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrackingBloc, TrackingState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          AppToast.success(context, state.successMessage!);
          context.pushReplacement(AppRoutes.dashboard, extra: 2);
          return;
        }

        if (state.errorMessage != null) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        if (state.loading || state.isCancelling) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final tracking = state.tracking ?? null;

        final isPacked = tracking?.trackingTimeline.any(
          (step) => step.stage == 'PACKED' && step.isCompleted,
        );

        final isCancelled = tracking?.trackingTimeline.any(
          (step) => step.stage == 'CANCELLED' && step.isCompleted,
        );

        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: AppAppBar(title: "${tracking?.orderId}"),
          bottomNavigationBar: isCancelled ?? false || state.tracking == null
              ? SizedBox()
              : Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(4),
                    vertical: context.hp(1),
                  ),
                  child: isPacked ?? false
                      ? Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: context.hp(6),
                                decoration: BoxDecoration(
                                  color: context.appTheme.black,
                                  borderRadius: BorderRadius.circular(
                                    context.radius(40),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.call_outlined,
                                      color: context.appTheme.white,
                                    ),
                                    SizedBox(width: context.wp(2)),
                                    Text(
                                      "Call driver",
                                      style: TextStyle(
                                        color: context.appTheme.white,
                                        fontSize: context.sp(15),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(width: context.wp(3)),

                            Expanded(
                              child: Container(
                                height: context.hp(6),
                                decoration: BoxDecoration(
                                  color: context.appTheme.white,
                                  borderRadius: BorderRadius.circular(
                                    context.radius(40),
                                  ),
                                  border: Border.all(
                                    color: context.appTheme.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline,
                                      color: context.appTheme.textPrimary,
                                    ),
                                    SizedBox(width: context.wp(2)),
                                    Text(
                                      "Get in Touch",
                                      style: TextStyle(
                                        fontSize: context.sp(15),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : InkWell(
                          onTap: state.isCancelling
                              ? null
                              : () {
                                  final trackingBloc = context
                                      .read<TrackingBloc>();

                                  cancelOrderSheet(
                                    context,
                                    orderId: orderId,
                                    trackingBloc: trackingBloc,
                                  );
                                },
                          child: Container(
                            height: context.hp(6),
                            decoration: BoxDecoration(
                              color: context.appTheme.error,
                              borderRadius: BorderRadius.circular(
                                context.radius(15),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.close_rounded,
                                  color: context.appTheme.white,
                                  size: context.sp(21),
                                ),
                                SizedBox(width: context.wp(2)),
                                Text(
                                  "Cancel Order",
                                  style: TextStyle(
                                    color: context.appTheme.white,
                                    fontSize: context.sp(15),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),

          body: state.tracking == null
              ? Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AppLottie(
                        height: context.hp(30),
                        asset: AppLottieAssets.notFound,
                      ),

                      Text(
                        "No Order Details Found",
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.all(context.wp(4)),

                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(context.radius(22)),

                        child: Image.asset(
                          'assets/images/map.png',

                          height: context.hp(22),

                          width: double.infinity,

                          fit: BoxFit.cover,
                        ),
                      ),

                      SizedBox(height: context.hp(2)),
                      Container(
                        padding: EdgeInsets.all(context.wp(5)),
                        decoration: BoxDecoration(
                          color: context.appTheme.white,
                          borderRadius: BorderRadius.circular(
                            context.radius(30),
                          ),
                          border: Border.all(
                            color: context.appTheme.border,
                            width: 0.6,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order Tracking',
                              style: TextStyle(
                                fontSize: context.sp(15),
                                fontWeight: FontWeight.bold,
                                color: context.appTheme.textPrimary,
                              ),
                            ),

                            SizedBox(height: context.hp(2.5)),

                            ...tracking!.trackingTimeline.asMap().entries.map((
                              entry,
                            ) {
                              final index = entry.key;
                              final step = entry.value;

                              final isLast =
                                  index == tracking.trackingTimeline.length - 1;

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    children: [
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        width: context.wp(7),
                                        height: context.wp(7),
                                        decoration: BoxDecoration(
                                          color: step.isCompleted
                                              ? context.appTheme.primary
                                              : context.appTheme.background,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: step.isCompleted
                                                ? context.appTheme.primary
                                                : context.appTheme.border,
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          step.stage == 'OUT_FOR_DELIVERY' &&
                                                  step.isCompleted
                                              ? Icons.local_shipping_rounded
                                              : step.isCompleted
                                              ? Icons.check_rounded
                                              : Icons.circle_outlined,
                                          color: step.isCompleted
                                              ? context.appTheme.white
                                              : context.appTheme.textSecondary,
                                          size: context.sp(18),
                                        ),
                                      ),

                                      if (!isLast)
                                        Container(
                                          width: context.wp(1),
                                          height: context.hp(5),
                                          color: step.isCompleted
                                              ? context.appTheme.primary
                                              : context.appTheme.border,
                                        ),
                                    ],
                                  ),

                                  SizedBox(width: context.wp(3)),

                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        top: context.hp(0.2),
                                        bottom: context.hp(2),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            step.title,
                                            style: TextStyle(
                                              fontSize: context.sp(13),
                                              fontWeight: step.isCompleted
                                                  ? FontWeight.bold
                                                  : FontWeight.w600,
                                              color: step.isCompleted
                                                  ? context.appTheme.primary
                                                  : context
                                                        .appTheme
                                                        .textPrimary,
                                            ),
                                          ),

                                          SizedBox(height: context.hp(0.4)),

                                          Text(
                                            step.description,
                                            style: TextStyle(
                                              fontSize: context.sp(11),
                                              fontWeight: FontWeight.w600,
                                              color: context
                                                  .appTheme
                                                  .textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),

                      SizedBox(height: context.hp(2)),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
