import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class DiscoverSearchBar extends StatelessWidget {
  const DiscoverSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.hp(6),
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.border.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(context.radius(15)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: context.appTheme.primary,
            size: context.sp(24),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Text(
              'Search Categories',
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
