import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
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

      backgroundColor: context.appTheme.white,

      centerTitle: true,

      toolbarHeight: context.hp(9),

      leadingWidth: showBackButton ? context.wp(18) : 0,

      leading: showBackButton
          ? Padding(
              padding: EdgeInsets.all(context.wp(3.5)),
              child: AppBackButton(onTap: onBackTap),
            )
          : null,

      title: Text(
        title,

        overflow: TextOverflow.ellipsis,

        style: TextStyle(
          fontSize: context.sp(18),
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111111),
          letterSpacing: -0.3,
        ),
      ),

      actions: actions,
    );
  }
}
