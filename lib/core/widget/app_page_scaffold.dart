import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppPageScaffold extends StatelessWidget {
  final Widget child;

  final bool resizeToAvoidBottomInset;

  final Color? backgroundColor;

  final EdgeInsetsGeometry padding;

  final PreferredSizeWidget? appBar;

  final Widget? bottomNavigationBar;

  final Widget? floatingActionButton;

  final FloatingActionButtonLocation?
  floatingActionButtonLocation;

  const AppPageScaffold({
    super.key,
    required this.child,
    this.resizeToAvoidBottomInset = true,
    this.backgroundColor,
    this.padding = EdgeInsets.zero,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,

      onTap: () {
        FocusScope.of(
          context,
        ).unfocus();
      },

      child: Scaffold(
        resizeToAvoidBottomInset:
            resizeToAvoidBottomInset,

        backgroundColor:
            backgroundColor ??
            AppColors.background,

        appBar: appBar,

        bottomNavigationBar:
            bottomNavigationBar,

        floatingActionButton:
            floatingActionButton,

        floatingActionButtonLocation:
            floatingActionButtonLocation,

        body: SafeArea(
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}