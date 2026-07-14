import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/animated_cart_fly.dart';
import 'package:housizy/core/widget/app_cart_button.dart';

class BottomActionBar extends StatelessWidget {
  final GlobalKey<AppCartButtonState> cartKey;
  const BottomActionBar({super.key, required this.cartKey});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        context.wp(4),
        context.hp(1),
        context.wp(4),
        context.hp(1),
      ),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Row(
        children: [
          Expanded(
            child: AnimatedCartFly(
              cartKey: cartKey,
              flyingWidget: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  image: const DecorationImage(
                    image: AssetImage("assets/images/cement.png"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              child: Container(
                height: context.hp(5),
                decoration: BoxDecoration(
                  color: context.appTheme.white,
                  borderRadius: BorderRadius.circular(context.radius(40)),
                  // border: Border.all(color: const Color(0xFFE4E4E4)),
                  boxShadow: [
                    BoxShadow(
                      color: context.appTheme.primary.withValues(alpha: 0.3),
                      offset: Offset(0, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Add to cart',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: InkWell(
              onTap: () {
                context.push(AppRoutes.dashboard, extra: 2);
              },
              child: Container(
                height: context.hp(5),
                decoration: BoxDecoration(
                  color: context.appTheme.primary,
                  borderRadius: BorderRadius.circular(context.radius(40)),
                  boxShadow: [
                    BoxShadow(
                      color: context.appTheme.black.withValues(alpha: 0.3),
                      offset: Offset(0, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'view cart',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
