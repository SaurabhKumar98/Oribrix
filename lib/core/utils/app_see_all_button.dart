import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class AppSeeAllButton extends StatelessWidget {
  const AppSeeAllButton({
    super.key,
    required this.onTap,
    this.text = 'See All',
  });

  final VoidCallback onTap;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: context.hp(5),
      child: Material(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(10)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.radius(10)),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: context.appTheme.border, width: 1),
              borderRadius: BorderRadius.circular(context.radius(10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.black.withValues(alpha: 0.8),
                  ),
                ),
                SizedBox(width: context.wp(1)),
                Icon(
                  Icons.play_arrow_rounded,
                  size: context.sp(13),
                  color: context.appTheme.black.withValues(alpha: 0.8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
