import 'package:flutter/material.dart';

import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class RfqHistoryError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const RfqHistoryError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(10)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(48),
              color: Colors.red,
            ),

            SizedBox(height: context.hp(1.5)),

            Text(
              'Unable to load RFQ history',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(17),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(0.8)),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(12),
                color: context.appTheme.textSecondary,
              ),
            ),

            SizedBox(height: context.hp(2)),

            SizedBox(
              height: context.hp(5.5),
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appTheme.primary,
                  foregroundColor: context.appTheme.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(14)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
