import 'package:flutter/material.dart';

import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class RfqHistoryEmpty extends StatelessWidget {
  const RfqHistoryEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(10)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: context.wp(22),
              width: context.wp(22),
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.request_quote_outlined,
                size: context.sp(40),
                color: context.appTheme.primary,
              ),
            ),

            SizedBox(height: context.hp(2)),

            Text(
              'No RFQs Found',
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(0.8)),

            Text(
              'Your quotation requests will appear here once you create an RFQ.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                height: 1.5,
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
