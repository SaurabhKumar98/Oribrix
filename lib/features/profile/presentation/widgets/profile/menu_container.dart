import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget menuContainer(
  BuildContext context, {
  required List menus,
  required Function(dynamic menu) onTap,
}) {
  return Container(
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      border: Border.all(color: context.appTheme.border, width: 1.5),
    ),

    child: ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: menus.length,

      separatorBuilder: (_, _) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(3)),
          child: Divider(height: 0.25, color: context.appTheme.border),
        );
      },

      itemBuilder: (context, index) {
        final menu = menus[index];

        return InkWell(
          borderRadius: BorderRadius.circular(context.radius(28)),

          onTap: () {
            onTap(menu);
          },

          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(1.5),
            ),

            child: Row(
              children: [
                Container(
                  width: context.wp(11),
                  height: context.wp(11),

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.appTheme.primary.withValues(alpha: 0.15),
                  ),

                  child: Icon(
                    menu.icon,
                    color: context.appTheme.primary,
                    size: context.sp(20),
                  ),
                ),

                SizedBox(width: context.wp(4)),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menu.title,
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.textPrimary.withValues(alpha: 0.85),
                        ),
                      ),

                      // if (menu.subtitle.isNotEmpty)
                      //   Padding(
                      //     padding: EdgeInsets.only(top: context.hp(0.4)),
                      //     child: Text(
                      //       menu.subtitle,
                      //       style: TextStyle(
                      //         fontSize: context.sp(12.5),
                      //         fontWeight: FontWeight.w500,
                      //         color: context.appTheme.textSecondary,
                      //       ),
                      //     ),
                      //   ),
                    ],
                  ),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: context.appTheme.textSecondary,
                  size: context.sp(22),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
