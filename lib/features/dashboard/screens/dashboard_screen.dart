import 'package:double_tap_to_exit/double_tap_to_exit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/services/notifications/notification_navigation.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';
import 'package:housizy/features/discover/presentation/screens/discover/discover_screen.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/screens/home/home_screen.dart';
import 'package:housizy/features/orders/presentation/screens/orders/orders_screen.dart';
import 'package:housizy/features/orders/presentation/screens/reorder_history/reorder_history_screen.dart';
import 'package:housizy/features/profile/presentation/screens/profile/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int initialIndex;

  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationNavigation.instance.markHomeReady();
    });
  }

  @override
  void dispose() {
    NotificationNavigation.instance.markHomeNotReady();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Shared across IndexedStack tabs so cart qty on Home rails and
    // Discover category cards stay in sync when changing either tab.
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => DashboardCubit()..changeTab(widget.initialIndex),
        ),
        BlocProvider(
          create: (_) =>
              HomeBloc(sl<HomeRepository>(), sl<CartRepository>())
                ..add(const HomeInitialLoaded()),
        ),
        BlocProvider(
          create: (_) =>
              DiscoverBloc(sl<DiscoverRepository>(), sl<CartRepository>())
                ..add(const DiscoverInitialLoaded()),
        ),
      ],
      child: const _DashboardView(),
    );
  }
}

class _NavDestination {
  final String label;
  final dynamic icon;
  final dynamic selectedIcon;

  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

const List<_NavDestination> _destinations = [
  _NavDestination(
    label: 'Home',
    icon: 'assets/icons/home.png',
    selectedIcon: 'assets/icons/home_selected.png',
  ),
  _NavDestination(
    label: 'Categories',
    icon: 'assets/icons/categories.png',
    selectedIcon: 'assets/icons/categories_selected.png',
  ),
  _NavDestination(
    label: 'My Orders',
    icon: 'assets/icons/orders.png',
    selectedIcon: 'assets/icons/orders_selected.png',
  ),
  _NavDestination(
    label: 'Order Again',
    icon: 'assets/icons/shuffle.png',
    selectedIcon: 'assets/icons/shuffle.png',
  ),
  _NavDestination(
    label: 'Profile',
    icon: 'assets/icons/profile.png',
    selectedIcon: 'assets/icons/profile_selected.png',
  ),
];

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, int>(
      builder: (context, currentIndex) {
        return PopScope(
          canPop: currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              return;
            }
            if (ModalRoute.of(context)?.isCurrent != true) {
              return;
            }

            if (currentIndex != 0) {
              context.read<DashboardCubit>().changeTab(0);
            }
          },
          child: DoubleTapToExit(
            snackBar: _exitSnackBar(context),
            child: Scaffold(
              backgroundColor: context.appTheme.background,
              body: Stack(
                children: [
                  // Keep tabs alive so home/discover cart qty on cards
                  // is not reset when switching bottom navigation.
                  Positioned.fill(
                    child: IndexedStack(
                      index: currentIndex,
                      children: [
                        const HomeScreen(),
                        const DiscoverScreen(),
                        if (GuestAccess.isSignedIn) ...[
                          const OrdersScreen(),
                          const ReorderHistoryScreen(),
                          const ProfileScreen(),
                        ] else ...[
                          const SizedBox.shrink(),
                          const SizedBox.shrink(),
                          const SizedBox.shrink(),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    left: context.wp(4),
                    right: context.wp(4),
                    bottom:
                        context.hp(1) + MediaQuery.paddingOf(context).bottom,
                    child: _floatingBar(context, currentIndex),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  SnackBar _exitSnackBar(BuildContext context) {
    return SnackBar(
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
          gradient: const LinearGradient(
            colors: [Color(0xFF1F1F1F), Color(0xFF2D2D2D)],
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
    );
  }

  Widget _floatingBar(BuildContext context, int currentIndex) {
    final theme = context.appTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(1),
        vertical: context.hp(0.8),
      ),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        border: Border.all(color: theme.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          for (int i = 0; i < _destinations.length; i++)
            Expanded(
              child: _navItem(
                context,
                destination: _destinations[i],
                isSelected: currentIndex == i,
                onTap: () async {
                  final accountTab = i >= 2;
                  if (accountTab && !await requireAccount(context)) return;
                  if (!context.mounted) return;
                  context.read<DashboardCubit>().changeTab(i);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _navItem(
    BuildContext context, {
    required _NavDestination destination,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = context.appTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: context.hp(0.8),
          horizontal: context.wp(0.3),
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.navy.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(context.radius(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconWidget(
              context,
              isSelected ? destination.selectedIcon : destination.icon,
              isSelected,
            ),
            SizedBox(height: context.hp(0.4)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                destination.label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: context.sp(10.5),
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? theme.navy : theme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconWidget(BuildContext context, dynamic icon, bool selected) {
    final size = context.wp(6);

    if (icon is IconData) {
      return Icon(
        icon,
        size: size,
        color: selected
            ? context.appTheme.primary
            : context.appTheme.textSecondary,
      );
    }

    return Image.asset(
      icon as String,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
