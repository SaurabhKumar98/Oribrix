import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_state.dart';

Widget bannerCard(BuildContext context, DiscoverState state) {
  return InkWell(
    onTap: () {
      context.push(
        AppRoutes.discoverProducts,
        extra: {
          'categoryId': state.selectedCategory?.id,
          'title': state.selectedCategory?.name ?? '',
          'image': 'assets/images/cement_selected.png',
        },
      );
    },
    child: Container(
      height: context.hp(18),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.radius(28)),
        image: DecorationImage(
          image: AssetImage('assets/images/cement_selected.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(context.wp(4)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radius(28)),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              context.appTheme.black.withValues(alpha: 0.55),
              Colors.transparent,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '${state.selectedCategory?.name ?? ''} · Premium',
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.w700,
                color: context.appTheme.white,
              ),
            ),

            SizedBox(height: context.hp(0.5)),

            Text(
              'Compare brands, vendors & prices',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
