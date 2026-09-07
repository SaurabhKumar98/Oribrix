import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class HomeErrorView extends StatelessWidget {
  final VoidCallback onRefresh;

  const HomeErrorView({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(10)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: context.wp(22),
                  height: context.wp(22),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: context.sp(40),
                    color: context.appTheme.primary,
                  ),
                ),

                SizedBox(height: context.hp(2.5)),

                Text(
                  'Data Not Found',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(21),
                    fontWeight: FontWeight.w800,
                    color: context.appTheme.textPrimary,
                  ),
                ),

                SizedBox(height: context.hp(2)),

                SizedBox(
                  width: context.wp(38),
                  height: context.hp(5.5),
                  child: ElevatedButton.icon(
                    onPressed: onRefresh,
                    icon: Icon(Icons.refresh_rounded, size: context.sp(19)),
                    label: Text(
                      'Refresh',
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appTheme.primary,
                      foregroundColor: context.appTheme.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.radius(12)),
                      ),
                    ),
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
