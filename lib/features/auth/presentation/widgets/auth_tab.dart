import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

class AuthTabSwitcher extends StatelessWidget {
  final bool isPhoneSelected;
  final ValueChanged<bool> onChanged;

  const AuthTabSwitcher({
    super.key,
    required this.isPhoneSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.hp(5.6),
      padding: EdgeInsets.all(context.spacing(3)),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEAEA),
        borderRadius: BorderRadius.circular(context.radius(40)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = (constraints.maxWidth - context.spacing(4)) / 2;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                left: isPhoneSelected ? 0 : tabWidth,
                top: 0,
                bottom: 0,
                child: Container(
                  width: tabWidth,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(context.radius(40)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        onChanged(true);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeInOut,
                          style: TextStyle(
                            fontSize: context.sp(14.5),
                            fontWeight: FontWeight.w700,
                            color: isPhoneSelected
                                ? Colors.white
                                : const Color(0xFF777777),
                          ),
                          child: const Text('Phone'),
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        onChanged(false);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeInOut,
                          style: TextStyle(
                            fontSize: context.sp(14.5),
                            fontWeight: FontWeight.w700,
                            color: !isPhoneSelected
                                ? Colors.white
                                : const Color(0xFF777777),
                          ),
                          child: const Text('Email'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
