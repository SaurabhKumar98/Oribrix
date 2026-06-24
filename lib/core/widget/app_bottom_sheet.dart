import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';


class AppBottomSheet extends StatelessWidget {
  final Widget child;

  final bool showHandle;

  final EdgeInsetsGeometry? padding;

  const AppBottomSheet({
    super.key,
    required this.child,
    this.showHandle = true,
    this.padding,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    bool isDismissible = true,
    bool isScrollControlled = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      isScrollControlled: isScrollControlled,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return AppBottomSheet(
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset =
        MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: bottomInset,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(32),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding:
                padding ??
                const EdgeInsets.fromLTRB(
                  24,
                  16,
                  24,
                  24,
                ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showHandle)
                  Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius:
                          BorderRadius.circular(100),
                    ),
                  ),

                if (showHandle)
                  const SizedBox(
                    height: 20,
                  ),

                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

