import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';

class OrderPlacedScreen extends StatefulWidget {
  const OrderPlacedScreen({super.key});

  @override
  State<OrderPlacedScreen> createState() => _OrderPlacedScreenState();
}

class _OrderPlacedScreenState extends State<OrderPlacedScreen> {
  Timer? _timer;

  bool _hasNavigated = false;

  int _secondsRemaining = 5;

  @override
  void initState() {
    super.initState();

    final cartSummary = sl<CartSummaryCubit>();
    cartSummary.reset();
    cartSummary.refresh();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _hasNavigated) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining <= 1) {
        timer.cancel();
        _goToDashboard();
        return;
      }

      setState(() {
        _secondsRemaining--;
      });
    });
  }

  void _goToDashboard() {
    if (!mounted || _hasNavigated) return;

    _hasNavigated = true;

    _timer?.cancel();

    context.go(AppRoutes.dashboard, extra: 2);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        _goToDashboard();
      },
      child: Scaffold(
        backgroundColor: context.appTheme.background,
        body: SingleChildScrollView(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppLottie(asset: AppLottieAssets.success),

                    Text(
                      'Order Placed',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: context.sp(26),
                        fontWeight: FontWeight.w800,
                        color: context.appTheme.success,
                      ),
                    ),

                    SizedBox(height: context.hp(1)),

                    Text(
                      'Your payment was successful and your order has been confirmed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                        color: context.appTheme.black,
                      ),
                    ),

                    SizedBox(height: context.hp(3)),

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(5),
                        vertical: context.hp(1.5),
                      ),

                      child: Column(
                        children: [
                          Text(
                            'Please wait...',
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.textSecondary,
                            ),
                          ),
                          SizedBox(height: context.hp(1)),

                          Text(
                            '$_secondsRemaining',
                            style: TextStyle(
                              fontSize: context.sp(30),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.primary,
                            ),
                          ),

                          SizedBox(height: context.hp(0.5)),

                          Text(
                            'Taking you to Orders',
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w600,
                              color: context.appTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
