import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/features/auth/presentation/bloc/login_bloc.dart';
import 'package:housizy/features/auth/presentation/screens/login_screen.dart';
import 'package:housizy/features/onboarding/screens/onboarding_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.onboarding,

    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        builder: (context, state) {
          return const OnboardingScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => sl<LoginBloc>(),
            child: const LoginScreen(),
          );
        },
      ),
    ],
  );
}
