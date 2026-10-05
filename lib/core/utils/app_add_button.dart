import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';

class AppAddButton extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  final String label;
  final bool icon;
  final bool enabled;
  final bool isLoading;
  final int itemCount;
  final int stockQuantity;

  const AppAddButton({
    super.key,
    this.onTap,
    this.onIncrement,
    this.onDecrement,
    this.label = 'Add',
    this.icon = true,
    this.enabled = true,
    this.isLoading = false,
    this.itemCount = 0,
    this.stockQuantity = 0,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartSummaryCubit, CartSummaryState>(
      builder: (context, state) {
        final int count = itemCount;

        if (count > 0) {
          return _buildCounter(context);
        }

        return _buildAddButton(
          context,
          isEnabled: enabled && onTap != null && stockQuantity > 0,
        );
      },
    );
  }

  Future<void> _refreshCartSummary(
    BuildContext context, {
    required int previousCount,
  }) async {
    for (int attempt = 0; attempt < 6; attempt++) {
      if (!context.mounted) return;

      await Future<void>.delayed(
        Duration(milliseconds: attempt == 0 ? 300 : 400),
      );

      if (!context.mounted) return;

      await context.read<CartSummaryCubit>().refresh();

      if (!context.mounted) return;

      final currentCount = context.read<CartSummaryCubit>().state.productCount;

      if (currentCount != previousCount) {
        return;
      }
    }
  }

  Future<void> _handleAdd(BuildContext context) async {
    if (!enabled || onTap == null || stockQuantity <= 0) return;

    final previousCount = context.read<CartSummaryCubit>().state.productCount;

    onTap!.call();

    await _refreshCartSummary(context, previousCount: previousCount);
  }

  Future<void> _handleIncrement(BuildContext context) async {
    if (!enabled || onIncrement == null) return;

    if (itemCount >= stockQuantity) {
      AppToast.info(
        context,
        'Only $stockQuantity units are available right now.',
      );
      return;
    }

    final previousCount = context.read<CartSummaryCubit>().state.productCount;

    onIncrement!.call();

    await _refreshCartSummary(context, previousCount: previousCount);
  }

  Future<void> _handleDecrement(BuildContext context) async {
    if (!enabled || onDecrement == null) return;

    final previousCount = context.read<CartSummaryCubit>().state.productCount;

    onDecrement!.call();

    await _refreshCartSummary(context, previousCount: previousCount);
  }

  Widget _buildAddButton(BuildContext context, {required bool isEnabled}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled && !isLoading ? () => _handleAdd(context) : null,
        borderRadius: BorderRadius.circular(context.radius(10)),
        child: Container(
          width: icon ? context.wp(10) : null,
          height: context.wp(8.5),
          padding: icon
              ? EdgeInsets.zero
              : EdgeInsets.symmetric(horizontal: context.wp(4)),
          decoration: BoxDecoration(
            color: isEnabled
                ? context.appTheme.white
                : context.appTheme.textSecondary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(context.radius(10)),
            border: Border(
              top: BorderSide(
                color: isEnabled
                    ? context.appTheme.black
                    : context.appTheme.textSecondary.withValues(alpha: 0.4),
                width: 1,
              ),
              left: BorderSide(
                color: isEnabled
                    ? context.appTheme.black
                    : context.appTheme.textSecondary.withValues(alpha: 0.4),
                width: 1,
              ),
              right: BorderSide(
                color: isEnabled
                    ? context.appTheme.black
                    : context.appTheme.textSecondary.withValues(alpha: 0.4),
                width: 2,
              ),
              bottom: BorderSide(
                color: isEnabled
                    ? context.appTheme.black
                    : context.appTheme.textSecondary.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            boxShadow: isEnabled
                ? [
                    BoxShadow(
                      color: context.appTheme.black.withValues(alpha: 0.20),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: context.wp(4),
                    height: context.wp(4),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.appTheme.black,
                    ),
                  )
                : icon
                ? Icon(
                    Icons.add_rounded,
                    size: context.sp(24),
                    weight: 900,
                    color: isEnabled
                        ? context.appTheme.black
                        : context.appTheme.textSecondary,
                  )
                : Text(
                    label,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w800,
                      color: isEnabled
                          ? context.appTheme.black
                          : context.appTheme.textSecondary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCounter(BuildContext context) {
    final bool canIncrement =
        enabled && onIncrement != null && itemCount < stockQuantity;

    return Container(
      height: context.hp(4),
      padding: EdgeInsets.symmetric(horizontal: context.wp(2.5)),
      decoration: BoxDecoration(
        color: context.appTheme.black,
        borderRadius: BorderRadius.circular(context.radius(10)),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.black.withValues(alpha: 0.20),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _counterButton(
            context,
            icon: Icons.remove_rounded,
            onTap: isLoading
                ? null
                : enabled
                ? () => _handleDecrement(context)
                : null,
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(2)),
            child: isLoading
                ? SizedBox(
                    width: context.wp(4),
                    height: context.wp(4),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.appTheme.white,
                    ),
                  )
                : Text(
                    '$itemCount',
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.white,
                    ),
                  ),
          ),

          _counterButton(
            context,
            icon: Icons.add_rounded,
            onTap: isLoading
                ? null
                : enabled
                ? () => _handleIncrement(context)
                : null,
            color: canIncrement
                ? context.appTheme.white
                : context.appTheme.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _counterButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback? onTap,
    Color? color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radius(8)),
        child: SizedBox(
          width: context.wp(5),
          child: Icon(
            icon,
            size: context.sp(17),
            color: color ?? context.appTheme.white,
          ),
        ),
      ),
    );
  }
}
