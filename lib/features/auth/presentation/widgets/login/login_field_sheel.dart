import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

/// Shared rounded container for the login inputs.
/// Highlights with the primary colour while the inner TextField has focus.
class LoginFieldShell extends StatefulWidget {
  final Widget child;

  const LoginFieldShell({super.key, required this.child});

  @override
  State<LoginFieldShell> createState() => _LoginFieldShellState();
}

class _LoginFieldShellState extends State<LoginFieldShell> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (value) => setState(() => _focused = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: context.hp(6.6),
        padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: Border.all(
            color: _focused ? AppColors.primary : AppColors.border,
            width: _focused ? 1.6 : 1.2,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}