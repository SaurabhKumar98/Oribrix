import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_event.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_state.dart';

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
          TrackingBloc(sl<TrackingRepository>())..add(const TrackingLoaded()),

      child: _OrderTrackingView(orderId: widget.orderId),
    );
  }
}

class _OrderTrackingView extends StatelessWidget {
  final String orderId;

  const _OrderTrackingView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TrackingBloc, TrackingState>(
      builder: (context, state) {
        if (state.loading || state.tracking == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final tracking = state.tracking!;

        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: AppAppBar(title: "Order $orderId"),

          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1),
              ),

              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: context.hp(6),

                      decoration: BoxDecoration(
                        color: context.appTheme.black,

                        borderRadius: BorderRadius.circular(context.radius(40)),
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

                        borderRadius: BorderRadius.circular(context.radius(40)),

                        border: Border.all(color: context.appTheme.border),
                      ),

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          const Icon(Icons.chat_bubble_outline),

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
              ),
            ),
          ),

          body: SingleChildScrollView(
            padding: EdgeInsets.all(context.wp(4)),

            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(context.radius(22)),

                  child: Image.asset(
                    tracking.mapImage,

                    height: context.hp(22),

                    width: double.infinity,

                    fit: BoxFit.cover,
                  ),
                ),

                SizedBox(height: context.hp(2)),

                Container(
                  width: double.infinity,

                  padding: EdgeInsets.all(context.wp(4)),

                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9EB),

                    borderRadius: BorderRadius.circular(context.radius(24)),

                    border: Border.all(color: const Color(0xFFF2D06B)),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          Container(
                            height: context.wp(10),

                            width: context.wp(10),

                            decoration: const BoxDecoration(
                              color: Color(0xFFFFF1D6),

                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.warning_amber_rounded,

                              color: Color(0xFFD87A00),
                            ),
                          ),

                          SizedBox(width: context.wp(2)),

                          Expanded(
                            child: Text(
                              tracking.warningTitle,

                              style: TextStyle(
                                fontSize: context.sp(15),

                                fontWeight: FontWeight.w800,

                                color: const Color(0xFF9E5200),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: context.hp(0.5)),

                      Text(
                        tracking.warningSubtitle,

                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w500,

                          color: const Color(0xFFB06C28),
                        ),
                      ),

                      SizedBox(height: context.hp(0.5)),

                      Wrap(
                        spacing: context.wp(2),

                        runSpacing: context.hp(1),

                        children: tracking.tags.map((tag) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(3),

                              vertical: context.hp(0.7),
                            ),

                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                context.radius(30),
                              ),

                              border: Border.all(
                                color: const Color(0xFFF0C85C),
                              ),
                            ),

                            child: Text(
                              tag,

                              style: TextStyle(
                                fontSize: context.sp(11),

                                fontWeight: FontWeight.w700,

                                color: const Color(0xFF9A5C00),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: context.hp(2)),

                Container(
                  padding: EdgeInsets.all(context.wp(5)),

                  decoration: BoxDecoration(
                    color: context.appTheme.white,

                    borderRadius: BorderRadius.circular(context.radius(30)),
                    border: Border.all(color: Colors.grey.shade300),
                  ),

                  child: Column(
                    children: tracking.steps.map((step) {
                      final index = tracking.steps.indexOf(step);

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Column(
                            children: [
                              Container(
                                height: context.wp(8),

                                width: context.wp(8),

                                decoration: BoxDecoration(
                                  color: step.completed
                                      ? Colors.black
                                      : step.active
                                      ? context.appTheme.primary
                                      : const Color(0xFFEAEAEA),

                                  shape: BoxShape.circle,
                                ),

                                child: step.completed
                                    ? Icon(
                                        Icons.check,
                                        color: context.appTheme.white,

                                        size: 18,
                                      )
                                    : step.active
                                    ? Icon(
                                        Icons.local_shipping,
                                        color: context.appTheme.white,
                                        size: 18,
                                      )
                                    : Center(
                                        child: Text(
                                          "${step.step}",

                                          style: TextStyle(
                                            color: step.active
                                                ? context.appTheme.white
                                                : Colors.grey,

                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                              ),

                              if (index != tracking.steps.length - 1)
                                Container(
                                  width: context.wp(1),

                                  height: context.hp(4.5),

                                  color: context.appTheme.black,
                                ),
                            ],
                          ),

                          SizedBox(width: context.wp(4)),

                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: context.hp(0.2)),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    step.title,

                                    style: TextStyle(
                                      fontSize: context.sp(18),

                                      fontWeight: FontWeight.w700,

                                      color: step.active
                                          ? context.appTheme.primary
                                          : context.appTheme.black,
                                    ),
                                  ),

                                  SizedBox(height: context.hp(0.3)),

                                  Text(
                                    step.subtitle,
                                    style: TextStyle(
                                      fontSize: context.sp(13),
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),

                SizedBox(height: context.hp(12)),
              ],
            ),
          ),
        );
      },
    );
  }
}
