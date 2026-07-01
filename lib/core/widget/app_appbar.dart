import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  final bool showBackButton;

  final List<Widget>? actions;

  final VoidCallback? onBackTap;

  const AppAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.actions,
    this.onBackTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(65);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      backgroundColor: Colors.white,

      toolbarHeight: context.hp(9),

      titleSpacing: context.wp(4),
      title: Row(
        children: [
          if (showBackButton) ...[
            AppBackButton(onTap: onBackTap),

            SizedBox(width: context.wp(3)),
          ],

          Expanded(
            child: Text(
              title,

              overflow: TextOverflow.ellipsis,

              style: TextStyle(
                fontSize: context.sp(22),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111111),
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),

      actions: actions,
    );
  }
}
