import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class OrderPlacedScreen extends StatefulWidget {
  const OrderPlacedScreen({super.key});

  @override
  State<OrderPlacedScreen> createState() => _OrderPlacedScreenState();
}

class _OrderPlacedScreenState extends State<OrderPlacedScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(seconds: 3), _goToDashboard);
  }

  void _goToDashboard() {
    if (!mounted) return;

    context.go(AppRoutes.dashboard, extra: 3);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: context.wp(28),
                  height: context.wp(28),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.appTheme.success.withValues(alpha: .12),
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: context.wp(22),
                    color: context.appTheme.success,
                  ),
                ),

                SizedBox(height: context.hp(3)),

                Text(
                  'Order Placed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(26),
                    fontWeight: FontWeight.w800,
                    color: context.appTheme.textPrimary,
                  ),
                ),

                SizedBox(height: context.hp(1)),

                Text(
                  'Your payment was successful and your order has been confirmed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    height: 1.5,
                    color: context.appTheme.textSecondary,
                  ),
                ),

                SizedBox(height: context.hp(4)),

                SizedBox(
                  width: context.sp(24),
                  height: context.sp(24),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: context.appTheme.primary,
                  ),
                ),

                SizedBox(height: context.hp(1.5)),

                Text(
                  'Taking you to your orders...',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    color: context.appTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
