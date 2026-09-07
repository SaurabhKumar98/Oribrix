import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/router/app_router.dart';
import 'package:housizy/core/theme/app_theme.dart';
import 'package:housizy/core/theme/theme_cubit.dart';
import 'package:housizy/core/theme/theme_state.dart';
import 'package:housizy/core/widget/app_cart_button.dart';

class HousizyApp extends StatelessWidget {
  const HousizyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => CartCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'oribrix',
            theme: AppTheme.lightTheme,
            routerConfig: AppRouter.router,
            builder: (context, child) {
              return SafeArea(
                top: false,
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
