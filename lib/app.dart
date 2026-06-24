import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/router/app_router.dart';
import 'package:housizy/core/theme/app_theme.dart';
import 'package:housizy/core/theme/theme_cubit.dart';
import 'package:housizy/core/theme/theme_state.dart';
class HousizyApp extends StatelessWidget {
  const HousizyApp({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit(),
      child: BlocBuilder<
          ThemeCubit,
          ThemeState>(
        builder: (
          context,
          state,
        ) {
          return MaterialApp.router(
            debugShowCheckedModeBanner:
                false,

            title: 'Housizy',

            theme:
                AppTheme.lightTheme,

            routerConfig:
                AppRouter.router,
          );
        },
      ),
    );
  }
}