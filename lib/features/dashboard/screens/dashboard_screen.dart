import 'package:double_tap_to_exit/double_tap_to_exit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/screeens/cart_screen.dart';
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
                  // margin: EdgeInsets.only(
                  //   left: context.wp(3),
                  //   right: context.wp(3),
                  //   bottom: context.hp(1),
                  //   top: context.hp(0.5),
                  // ),
                  padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
                  decoration: BoxDecoration(
                    color: context.appTheme.white,
                    // borderRadius: BorderRadius.circular(context.radius(20)),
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
                        icon: Icons.home_outlined,
                        selectedIcon: Icons.home,
                        label: 'Home',
                      ),

                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 1,
                        icon: Icons.explore_outlined,
                        selectedIcon: Icons.explore,
                        label: 'Discover',
                      ),

                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 2,
                        icon: Icons.shopping_cart_outlined,
                        selectedIcon: Icons.shopping_cart,
                        label: 'Cart',
                      ),

                      // Transform.translate(
                      //   offset: Offset(0, -context.hp(3)),
                      //   child: GestureDetector(
                      //     onTap: () {
                      //       context.read<DashboardCubit>().changeTab(2);
                      //     },
                      //     child: AnimatedContainer(
                      //       duration: const Duration(milliseconds: 250),
                      //       width: context.wp(17),
                      //       height: context.wp(17),
                      //       decoration: BoxDecoration(
                      //         shape: BoxShape.circle,
                      //         color: context.appTheme.primary,
                      //         border: Border.all(color: Colors.white, width: 4),
                      //         boxShadow: [
                      //           BoxShadow(
                      //             color: context.appTheme.primary.withValues(
                      //               alpha: 0.28,
                      //             ),
                      //             blurRadius: 18,
                      //             offset: const Offset(0, 8),
                      //           ),
                      //         ],
                      //       ),
                      //       child: Icon(
                      //         Icons.shopping_cart_outlined,
                      //         color: context.appTheme.white,
                      //         size: context.sp(24),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 3,
                        icon: Icons.inventory_2_outlined,
                        selectedIcon: Icons.inventory_2,
                        label: 'Orders',
                      ),

                      _navItem(
                        context,
                        currentIndex: currentIndex,
                        index: 4,
                        icon: Icons.person_outline,
                        selectedIcon: Icons.person,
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
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.read<DashboardCubit>().changeTab(index);
      },
      child: SizedBox(
        width: context.wp(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                isSelected ? selectedIcon : icon,
                key: ValueKey(isSelected),
                size: context.sp(22),
                color: isSelected
                    ? context.appTheme.primary
                    : context.appTheme.textSecondary,
              ),
            ),

            SizedBox(height: context.hp(0.35)),

            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected
                    ? context.appTheme.primary
                    : context.appTheme.textSecondary,
              ),
              child: Text(label),
            ),

            SizedBox(height: context.hp(0.45)),

            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              width: isSelected ? context.wp(5) : 0,
              height: context.hp(0.35),
              decoration: BoxDecoration(
                color: context.appTheme.primary,
                borderRadius: BorderRadius.circular(context.radius(20)),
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
  const CartScreen(isBackButton: false),
  const OrdersScreen(),
  const ProfileScreen(),
];
