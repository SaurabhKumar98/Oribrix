import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';

Widget _expressEstimate(BuildContext context, int minutes) {
  final theme = context.appTheme;
  return Row(
    children: [
      Flexible(
        child: Text(
          'Estimated delivery in',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: context.sp(11),
            fontWeight: FontWeight.w500,
            color: theme.textSecondary,
          ),
        ),
      ),
      SizedBox(width: context.wp(1.4)),
      Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(1.5),
          vertical: context.hp(0.2),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE14A),
          borderRadius: BorderRadius.circular(context.radius(6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bolt_rounded,
              size: context.sp(12),
              color: const Color(0xFF1A1A1A),
            ),
            SizedBox(width: context.wp(0.3)),
            Text(
              '$minutes min',
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1A1A),
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget deliveryPreference(BuildContext context) {
  return BlocBuilder<CartBloc, CartState>(
    builder: (context, state) {
      final theme = context.appTheme;

      final isExpress = state.cart?.isExpressOpted ?? false;
      final expected = state.cart?.expectedDelivery;
      final hasExpressDelivery =
          state.cart?.items.any((item) => item.isExpressEligible) ?? false;
      final expressEnabled =
          hasExpressDelivery && !state.expressQuoteUnavailable;
      final expressSelected = expressEnabled && state.shiprocketExpressSelected;
      final estimateMinutes = state.expressQuote?.estimatedDeliveryMinutes;

      Widget radioDot(bool selected) {
        return Container(
          width: context.sp(18),
          height: context.sp(18),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? theme.navy : theme.border,
              width: selected ? 5.5 : 1.6,
            ),
          ),
        );
      }

      Widget option({
        required IconData icon,
        required Color iconColor,
        required String title,
        required String subtitle,
        required bool selected,
        required VoidCallback onTap,
        String? badge,
        bool enabled = true,
        Color? subtitleColor,
        Widget? subtitleWidget,
      }) {
        final effectiveIcon = enabled ? iconColor : theme.textSecondary;
        final titleColor = enabled ? theme.textPrimary : theme.textSecondary;
        final subColor = subtitleColor ?? theme.textSecondary;
        return InkWell(
          borderRadius: BorderRadius.circular(context.radius(14)),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3),
              vertical: context.hp(1),
            ),
            decoration: BoxDecoration(
              color: !enabled
                  ? theme.border.withValues(alpha: 0.18)
                  : selected
                  ? theme.navy.withValues(alpha: 0.07)
                  : theme.white,
              borderRadius: BorderRadius.circular(context.radius(14)),
              border: Border.all(
                color: !enabled
                    ? theme.border.withValues(alpha: 0.5)
                    : selected
                    ? theme.navy
                    : theme.border.withValues(alpha: 0.7),
                width: selected && enabled ? 1.2 : 0.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: context.wp(9),
                  height: context.wp(9),
                  decoration: BoxDecoration(
                    color: effectiveIcon.withValues(
                      alpha: enabled ? 0.12 : 0.08,
                    ),
                    borderRadius: BorderRadius.circular(context.radius(10)),
                  ),
                  child: Icon(icon, size: context.sp(18), color: effectiveIcon),
                ),
                SizedBox(width: context.wp(3)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: context.wp(1.6),
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: context.sp(13.5),
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          if (badge != null && badge.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(1.8),
                                vertical: context.hp(0.15),
                              ),
                              decoration: BoxDecoration(
                                color: theme.navy.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  context.radius(20),
                                ),
                              ),
                              child: Text(
                                badge,
                                style: TextStyle(
                                  fontSize: context.sp(9.5),
                                  fontWeight: FontWeight.w800,
                                  color: theme.navy,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (subtitleWidget != null) ...[
                        SizedBox(height: context.hp(0.35)),
                        subtitleWidget,
                      ] else if (subtitle.isNotEmpty) ...[
                        SizedBox(height: context.hp(0.2)),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            fontWeight: enabled
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: subColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: context.wp(2)),
                radioDot(enabled && selected),
              ],
            ),
          ),
        );
      }

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.wp(3)),
        decoration: BoxDecoration(
          color: theme.white,
          borderRadius: BorderRadius.circular(context.radius(16)),
          border: Border.all(color: theme.border.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: theme.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            option(
              icon: Icons.flash_on_rounded,
              iconColor: Colors.orange,
              title: 'Express Delivery',
              subtitle: expressEnabled ? '' : 'Not available',
              subtitleColor: expressEnabled ? null : theme.error,
              subtitleWidget: expressEnabled && estimateMinutes != null
                  ? _expressEstimate(context, estimateMinutes)
                  : null,
              selected: expressSelected,
              enabled: expressEnabled,
              onTap: () {
                final bloc = context.read<CartBloc>();
                bloc.add(const SelectShiprocketExpress());
                if (!isExpress) {
                  bloc.add(const UpdateCartInstructions(isExpressOpted: true));
                }
              },
            ),
            if (expected != null) SizedBox(height: context.hp(1)),
            if (expected != null)
              option(
                icon: Icons.local_shipping_outlined,
                iconColor: theme.navy,
                title: expected.title,
                subtitle: expected.windowLabel,
                badge: expected.isCargo ? 'Cargo Delivery' : null,
                selected: !expressSelected,
                onTap: () {
                  final bloc = context.read<CartBloc>();
                  bloc.add(const ClearShiprocketExpress());
                  if (isExpress) {
                    bloc.add(
                      const UpdateCartInstructions(isExpressOpted: false),
                    );
                  }
                },
              ),
          ],
        ),
      );
    },
  );
}
