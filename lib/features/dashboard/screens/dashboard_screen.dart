import 'package:double_tap_to_exit/double_tap_to_exit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/discover/presentation/screens/discover/discover_screen.dart';
import 'package:housizy/features/home/presentation/screens/home/home_screen.dart';
import 'package:housizy/features/orders/presentation/screens/orders/orders_screen.dart';
import 'package:housizy/features/profile/presentation/screens/profile/profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  final int initialIndex;

  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit()..changeTab(initialIndex),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, int>(
      builder: (context, currentIndex) {
        return PopScope(
          canPop: currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && currentIndex != 0) {
              context.read<DashboardCubit>().changeTab(0);
            }
          },
          child: SafeArea(
            top: false,
            child: DoubleTapToExit(
              snackBar: SnackBar(
                behavior: SnackBarBehavior.floating,

                elevation: 0,

                margin: EdgeInsets.symmetric(
                  horizontal: context.wp(5),
                  vertical: context.hp(1),
                ),

                backgroundColor: Colors.transparent,

                content: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(4),
                    vertical: context.hp(1),
                  ),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.radius(18)),

                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1F1F1F),
                        const Color(0xFF2D2D2D),
                      ],
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: context.appTheme.black.withValues(alpha: 0.18),

                        blurRadius: 18,

                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      Container(
                        width: context.wp(10),
                        height: context.wp(10),

                        decoration: BoxDecoration(
                          color: context.appTheme.white.withValues(alpha: 0.12),

                          shape: BoxShape.circle,
                        ),

                        child: Icon(
                          Icons.exit_to_app_rounded,
                          color: context.appTheme.white,
                          size: context.sp(18),
                        ),
                      ),

                      SizedBox(width: context.wp(3)),

                      Expanded(
                        child: Text(
                          'Tap again to exit',

                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              child: Scaffold(
                backgroundColor: context.appTheme.background,
                body: _screens[currentIndex],
                bottomNavigationBar: Container(
                  height: context.hp(7.5),
                  padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
                  decoration: BoxDecoration(
                    color: context.appTheme.white,
                    boxShadow: [
                      BoxShadow(
                        color: context.appTheme.black.withValues(alpha: 0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 0,
                        icon: 'assets/icons/home.png',
                        selectedIcon: 'assets/icons/home_selected.png',
                        label: 'Home',
                      ),

                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 1,
                        icon: 'assets/icons/categories.png',
                        selectedIcon: 'assets/icons/categories_selected.png',
                        label: 'Categories',
                      ),

                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 2,
                        icon: 'assets/icons/orders.png',
                        selectedIcon: 'assets/icons/orders_selected.png',
                        label: 'Order History',
                      ),

                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 3,
                        icon: 'assets/icons/profile.png',
                        selectedIcon: 'assets/icons/profile_selected.png',
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(
    BuildContext context, {
    required int currentIndex,
    required int index,
    required String icon,
    required String selectedIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.read<DashboardCubit>().changeTab(index);
      },
      child: SizedBox(
        width: context.wp(18),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              width: isSelected ? context.wp(10) : 0,
              height: context.hp(0.35),
              decoration: BoxDecoration(
                color: context.appTheme.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(context.radius(20)),
                  bottomRight: Radius.circular(context.radius(20)),
                ),
              ),
            ),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(scale: animation, child: child);
                    },
                    child: Image.asset(
                      isSelected ? selectedIcon : icon,
                      key: ValueKey(isSelected),
                      width: context.wp(6),
                      height: context.wp(6),
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: context.hp(0.5)),

                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: isSelected
                          ? context.appTheme.black
                          : context.appTheme.textSecondary,
                    ),
                    child: Text(label),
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

final List<Widget> _screens = [
  const HomeScreen(),
  const DiscoverScreen(),
  const OrdersScreen(),
  const ProfileScreen(),
];
