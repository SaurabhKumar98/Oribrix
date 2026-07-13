import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget menuContainer(
  BuildContext context, {
  required List menus,
  required Function(dynamic menu) onTap,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(28)),
      border: Border.all(color: Colors.grey.shade200, width: 1.5),
    ),

    child: ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: menus.length,

      separatorBuilder: (_, _) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
          child: Divider(height: 1, color: Colors.grey.shade200),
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
              horizontal: context.wp(5),
              vertical: context.hp(2),
            ),

            child: Row(
              children: [
                Container(
                  width: context.wp(12),
                  height: context.wp(12),

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.15),
                  ),

                  child: Icon(
                    menu.icon,
                    color: AppColors.primary,
                    size: context.sp(22),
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
                          fontSize: context.sp(15.5),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1D1D1D),
                        ),
                      ),

                      if (menu.subtitle.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: context.hp(0.4)),
                          child: Text(
                            menu.subtitle,
                            style: TextStyle(
                              fontSize: context.sp(12.5),
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF8A8A8A),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: const Color(0xFFB0B0B0),
                  size: context.sp(24),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
