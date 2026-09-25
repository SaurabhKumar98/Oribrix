import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';

class AppAddButton extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  final String label;
  final bool icon;
  final bool enabled;
  final int itemCount;

  const AppAddButton({
    super.key,
    this.onTap,
    this.onIncrement,
    this.onDecrement,
    this.label = 'Add',
    this.icon = true,
    this.enabled = true,
    this.itemCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartSummaryCubit, CartSummaryState>(
      builder: (context, state) {
        final int count = itemCount;

        if (count > 0) {
          return _buildCounter(context);
        }

        return _buildAddButton(context, isEnabled: enabled && onTap != null);
      },
    );
  }

  Future<void> _refreshCartSummary(BuildContext context) async {
    if (!context.mounted) return;

    await context.read<CartSummaryCubit>().refresh();
  }

  Future<void> _handleAdd(BuildContext context) async {
    if (!enabled || onTap == null) return;

    onTap!.call();

    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (!context.mounted) return;

    await _refreshCartSummary(context);
  }

  Future<void> _handleIncrement(BuildContext context) async {
    if (!enabled || onIncrement == null) return;

    onIncrement!.call();

    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (!context.mounted) return;

    await _refreshCartSummary(context);
  }

  Future<void> _handleDecrement(BuildContext context) async {
    if (!enabled || onDecrement == null) return;

    onDecrement!.call();

    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (!context.mounted) return;

    await _refreshCartSummary(context);
  }

  Widget _buildAddButton(BuildContext context, {required bool isEnabled}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? () => _handleAdd(context) : null,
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
            child: icon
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
            onTap: enabled ? () => _handleDecrement(context) : null,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(2)),
            child: Text(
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
            onTap: enabled ? () => _handleIncrement(context) : null,
          ),
        ],
      ),
    );
  }

  Widget _counterButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback? onTap,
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
            color: context.appTheme.white,
          ),
        ),
      ),
    );
  }
}
