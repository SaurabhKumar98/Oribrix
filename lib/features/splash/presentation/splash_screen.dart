import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();

    Timer(const Duration(seconds: 5), () {
      context.go(AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,

          children: [
            Image.asset("assets/images/splash.jpg", fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,

                  colors: [
                    Colors.black.withValues(alpha: 0.08),

                    Colors.black.withValues(alpha: 0.15),

                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.2, -0.3),

                  radius: 1.2,

                  colors: [
                    const Color(0xFF00BFFF).withValues(alpha: 0.18),

                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: context.hp(1),
              left: context.wp(10),
              right: context.wp(10),

              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(1),
                      vertical: context.hp(0.2),
                    ),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),

                      color: Colors.white.withValues(alpha: 0.08),

                      // border: Border.all(
                      //   color: Colors.white.withValues(alpha: 0.18),
                      // ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),

                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),

                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),

                      child: AnimatedBuilder(
                        animation: _controller,

                        builder: (context, child) {
                          return LinearProgressIndicator(
                            value: _controller.value,

                            minHeight: context.hp(0.55),

                            backgroundColor: Colors.transparent,

                            valueColor: const AlwaysStoppedAnimation(
                              Color(0xFF39B8FF),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
