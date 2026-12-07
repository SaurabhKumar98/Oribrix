import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/router/app_router.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/session_manager.dart';
import 'package:housizy/core/shared/cubits/session/session_service.dart';
import 'package:housizy/core/theme/app_theme.dart';
import 'package:housizy/core/theme/theme_cubit.dart';
import 'package:housizy/core/theme/theme_state.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';

class HousizyApp extends StatefulWidget {
  const HousizyApp({super.key});

  @override
  State<HousizyApp> createState() => _HousizyAppState();
}

class _HousizyAppState extends State<HousizyApp> {
  StreamSubscription<void>? _sessionSub;

  @override
  void initState() {
    super.initState();

    _sessionSub = sl<SessionManager>().sessionExpiredStream.listen((_) async {
      try {
        await sl<SessionService>().clearUserSession();
      } catch (e) {
        debugPrint('AUTO LOGOUT ERROR => $e');
      }

      AppRouter.router.go(AppRoutes.login); // clears the whole stack
      sl<SessionManager>().resetHandlingFlag();
    });
  }

  @override
  void dispose() {
    _sessionSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider.value(value: sl<CartCubit>()),
        BlocProvider.value(
          value: sl<CartSummaryCubit>()..getCartSummary(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'oribrix',
            theme: AppTheme.lightTheme,
            routerConfig: AppRouter.router,
            builder: (context, child) {
              final background = Theme.of(context).scaffoldBackgroundColor;
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                  statusBarBrightness: Brightness.light,
                  systemNavigationBarColor: background,
                  systemNavigationBarIconBrightness: Brightness.dark,
                ),
                child: ColoredBox(
                  color: background,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}