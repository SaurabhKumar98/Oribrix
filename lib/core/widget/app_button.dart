import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';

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
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor:
              AppColors.primary.withValues(alpha: 0.6),
          padding:
              padding ??
              const EdgeInsets.symmetric(
                horizontal: 20,
              ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              borderRadius,
            ),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  if (prefix != null) ...[
                    prefix!,
                    const SizedBox(width: 8),
                  ],

                  Flexible(
                    child: Text(
                      text,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),

                  if (suffix != null) ...[
                    const SizedBox(width: 8),
                    suffix!,
                  ],
                ],
              ),
      ),
    );
  }
}