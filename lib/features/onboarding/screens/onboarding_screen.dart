import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:housizy/features/onboarding/cubit/onboarding_state.dart';
import 'package:housizy/features/onboarding/widgets/future_item.dart';
import 'package:housizy/features/splash/presentation/screens/splash_video_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatelessWidget {
  const _OnboardingView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        // if (state.navigateToAuth) {
        //   context.go(AppRoutes.login);
        // }
      },
      child: Scaffold(
        backgroundColor: context.appTheme.background,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: context.hp(50),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                context.radius(34),
                              ),
                              image: const DecorationImage(
                                image: AssetImage(
                                  'assets/images/onboarding.png',
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          Positioned(
                            top: context.hp(5),
                            left: context.wp(6),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.spacing(14),
                                vertical: context.spacing(6),
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    context.appTheme.white.withValues(
                                      alpha: 0.65,
                                    ),
                                    context.appTheme.white.withValues(
                                      alpha: 0.45,
                                    ),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(
                                  context.radius(30),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: context.spacing(8),
                                    height: context.spacing(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: context.appTheme.primary,
                                    ),
                                  ),

                                  SizedBox(width: context.spacing(8)),

                                  Text(
                                    'ORIBRIX',
                                    style: TextStyle(
                                      fontSize: context.sp(12),
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.3,
                                      color: context.appTheme.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          Positioned(
                            bottom: context.spacing(20),
                            left: context.spacing(20),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.spacing(14),
                                vertical: context.spacing(6),
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    context.appTheme.white.withValues(
                                      alpha: 0.85,
                                    ),
                                    context.appTheme.white.withValues(
                                      alpha: 0.75,
                                    ),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(
                                  context.radius(30),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(context.spacing(3)),
                                    decoration: BoxDecoration(
                                      color: context.appTheme.primary
                                          .withValues(alpha: 0.08),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.verified_user_outlined,
                                      size: context.sp(18),
                                      color: context.appTheme.primary,
                                    ),
                                  ),

                                  SizedBox(width: context.spacing(12)),

                                  Text(
                                    'On-time. Every time.',
                                    style: TextStyle(
                                      fontSize: context.sp(14),
                                      fontWeight: FontWeight.w700,
                                      color: context.appTheme.textPrimary,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.spacing(26),
                          vertical: context.spacing(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Build it.\n',
                                    style: TextStyle(
                                      fontSize: context.sp(30),
                                      fontWeight: FontWeight.w800,
                                      height: 1.08,
                                      color: context.appTheme.textPrimary,
                                      letterSpacing: -1,
                                    ),
                                  ),

                                  TextSpan(
                                    text: 'Delivered in 60 min.',
                                    style: TextStyle(
                                      fontSize: context.sp(30),
                                      fontWeight: FontWeight.w800,
                                      height: 1.08,
                                      color: context.appTheme.primary,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: context.spacing(15)),

                            Text(
                              'Cement, steel and bricks for your site — at bulk prices, on your schedule.',
                              style: TextStyle(
                                fontSize: context.sp(15),
                                fontWeight: FontWeight.w400,
                                height: 1.7,
                                color: context.appTheme.textSecondary,
                              ),
                            ),

                            SizedBox(height: context.spacing(20)),

                            Row(
                              children: [
                                Expanded(
                                  child: FeatureItem(
                                    icon: Icons.access_time_rounded,
                                    title: '60 min\nDelivery',
                                  ),
                                ),

                                Container(
                                  width: 1,
                                  height: context.hp(7),
                                  color: context.appTheme.border,
                                ),

                                Expanded(
                                  child: FeatureItem(
                                    icon: Icons.workspace_premium_outlined,
                                    title: 'Best\nQuality',
                                  ),
                                ),

                                Container(
                                  width: 1,
                                  height: context.hp(7),
                                  color: context.appTheme.border,
                                ),

                                Expanded(
                                  child: FeatureItem(
                                    icon: Icons.local_offer_outlined,
                                    title: 'Bulk\nPrices',
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: context.spacing(20)),

                            AppButton(
                              suffix: Icon(Icons.arrow_forward, size: 20),
                              text: 'Get Started',
                              onTap: () {
                                final token = AppPreferences.getAccessToken();
                                print("Access Token :$token");

                                if (token != null && token.isNotEmpty) {
                                  // context.goNamed(
                                  //   AppRoutes.dashboardName,
                                  //   extra: 0,
                                  // );
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SplashAnimationScreen(),
                                    ),
                                  );
                                } else {
                                  context.goNamed(AppRoutes.loginName);
                                }
                              },
                            ),

                            SizedBox(height: context.spacing(28)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
