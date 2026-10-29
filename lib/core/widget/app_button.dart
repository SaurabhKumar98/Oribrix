import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class AppButton extends StatelessWidget {
  final String text;

  final VoidCallback? onTap;

  final bool isLoading;

  final double height;

  final double borderRadius;

  final EdgeInsetsGeometry? padding;

  final Widget? prefix;

  final Widget? suffix;

  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.isLoading = false,
    this.height = 58,
    this.borderRadius = 30,
    this.padding,
    this.prefix,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.navy,
          foregroundColor: context.appTheme.white,
          disabledBackgroundColor: AppColors.navy.withValues(
            alpha: 0.6,
          ),
          padding: padding ?? EdgeInsets.symmetric(horizontal: context.wp(4)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: context.wp(4),
                width: context.wp(4),
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: context.appTheme.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (prefix != null) ...[
                    prefix!,
                    SizedBox(width: context.wp(2)),
                  ],

                  Flexible(
                    child: Text(
                      text,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  if (suffix != null) ...[
                    SizedBox(width: context.wp(2)),
                    suffix!,
                  ],
                ],
              ),
      ),
    );
  }
}
