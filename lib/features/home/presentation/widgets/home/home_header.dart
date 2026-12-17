import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_delivery_location_bottom_sheet.dart';
import 'package:housizy/features/cart/domain/utils/apply_cart_item_count.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_tone.dart';

Widget homeHeader(
  BuildContext context, {
  String notificationCount = '0',
  VoidCallback? onSearchTap,
}) {
  return _HomeHeader(
    notificationCount: notificationCount,
    onSearchTap: onSearchTap,
  );
}

class _HomeHeader extends StatefulWidget {
  final String notificationCount;
  final VoidCallback? onSearchTap;

  const _HomeHeader({
    required this.notificationCount,
    required this.onSearchTap,
  });

  @override
  State<_HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<_HomeHeader> with WidgetsBindingObserver {
  String _selectedLocation = 'Select address';

  bool _hasCheckedLocation = false;
  bool _isOpeningLocationSheet = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadSavedLocation();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLocalLocation();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _loadSavedLocation() {
    final String? localAddress = AppPreferences.getSelectedFullAddress();

    if (!mounted) {
      return;
    }

    if (localAddress != null && localAddress.trim().isNotEmpty) {
      setState(() {
        _selectedLocation = localAddress.trim();
      });
    } else {
      setState(() {
        _selectedLocation = 'Select address';
      });
    }
  }

  Future<void> _checkLocalLocation() async {
    if (!mounted || _hasCheckedLocation || _isOpeningLocationSheet) {
      return;
    }

    _hasCheckedLocation = true;
    if (!GuestAccess.isSignedIn) return;

    final String? localAddress = AppPreferences.getSelectedFullAddress();

    if (localAddress != null && localAddress.trim().isNotEmpty) {
      return;
    }

    await _openLocationSheet();
  }

  Future<void> _openLocationSheet() async {
    if (!mounted || _isOpeningLocationSheet) {
      return;
    }
    if (!GuestAccess.isSignedIn) {
      final signedIn = await requireAccount(context);
      if (!signedIn || !mounted) return;
    }

    _isOpeningLocationSheet = true;

    try {
      final result = await AppDeliveryLocationBottomSheet.show(
        context,
        onAddAddress: () async {
          await context.push(AppRoutes.addAddress);
        },
        onUseLiveLocation: (prefill) async {
          final saved =
              await context.push(AppRoutes.addAddress, extra: prefill);
          if (!context.mounted) return;
          if (saved == true) {
            context.read<HomeBloc>().add(const HomeRefreshed());
            _refreshSavedLocation(null);
          }
        },
        onAddressSelected: (address) {
          if (address == null || !context.mounted) {
            return;
          }

          context.read<HomeBloc>().add(const HomeRefreshed());
        },
      );

      if (!mounted) {
        return;
      }

      _refreshSavedLocation(result);
    } finally {
      _isOpeningLocationSheet = false;
    }
  }

  Future<void> _handleLocationTap() async {
    await _openLocationSheet();
  }

  void _refreshSavedLocation(dynamic address) {
    if (!mounted) {
      return;
    }

    final String? localAddress = AppPreferences.getSelectedFullAddress();

    String location = 'Select address';

    if (localAddress != null && localAddress.trim().isNotEmpty) {
      location = localAddress.trim();
    } else if (address != null) {
      final dynamic selectedAddress = address.address;

      if (selectedAddress is String && selectedAddress.trim().isNotEmpty) {
        location = selectedAddress.trim();
      }
    }

    if (_selectedLocation == location) {
      return;
    }

    setState(() {
      _selectedLocation = location;
    });
  }

  String _getLocationText() {
    final String? localAddress = AppPreferences.getSelectedFullAddress();

    if (localAddress != null && localAddress.trim().isNotEmpty) {
      return localAddress.trim();
    }

    return _selectedLocation;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadSavedLocation();
    }
  }

  Future<void> _handleSearchTap() async {
    if (widget.onSearchTap != null) {
      widget.onSearchTap!();
      return;
    }

    final result = await context.push(AppRoutes.search);

    if (!mounted) {
      return;
    }

    _applyReturnedProducts(result);

    await context.read<CartSummaryCubit>().refresh();
  }

  void _applyReturnedProducts(dynamic result) {
    if (result is! Map || result['products'] is! List) {
      return;
    }

    for (final item in result['products'] as List) {
      if (item is! Map) {
        continue;
      }

      final productId = item['productId']?.toString();
      final itemCountValue = item['itemCount'];
      final itemCount = itemCountValue is num ? itemCountValue.toInt() : 0;

      if (productId == null || productId.isEmpty) {
        continue;
      }

      applyCartItemCount(
        context,
        productId: productId,
        itemCount: itemCount,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: HomeToneBuilder(
        builder: (context, tone) {
          return Container(
            width: double.infinity,
            color: tone.tint(theme.background),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(0.8),
                  context.wp(4),
                  context.hp(1.2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: _locationBlock(context)),
                        SizedBox(width: context.wp(3)),
                        _bell(context, widget.notificationCount),
                      ],
                    ),
                    SizedBox(height: context.hp(1.4)),
                    _searchBar(context, tone.start),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _locationBlock(BuildContext context) {
    final theme = context.appTheme;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: _handleLocationTap,
        borderRadius: BorderRadius.circular(context.radius(10)),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: context.hp(0.3)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delivering to',
                style: TextStyle(
                  fontSize: context.sp(11.5),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                  color: theme.textSecondary,
                ),
              ),
              SizedBox(height: context.hp(0.3)),
              Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: context.sp(16),
                    color: AppColors.navy,
                  ),
                  SizedBox(width: context.wp(1)),
                  Flexible(
                    child: Text(
                      _getLocationText(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(14.5),
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: context.wp(0.5)),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: context.sp(20),
                    color: AppColors.navy,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchBar(BuildContext context, Color accent) {
    final theme = context.appTheme;
    final radius = BorderRadius.circular(context.radius(14));

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: theme.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: theme.white,
        borderRadius: radius,
        child: InkWell(
          onTap: _handleSearchTap,
          borderRadius: radius,
          child: Container(
            height: context.hp(5.6),
            padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: AppColors.navy.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: context.sp(21),
                  color: AppColors.navy,
                ),
                SizedBox(width: context.wp(2.5)),
                Expanded(
                  child: Text(
                    'Search for products',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w400,
                      color: theme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bell(BuildContext context, String count) {
    final theme = context.appTheme;
    final size = context.wp(10.5);
    final hasCount = count != '0' && count.isNotEmpty;
    final parsed = int.tryParse(count);
    final label = parsed != null && parsed > 9 ? '9+' : count;

    return GestureDetector(
      onTap: () async {
        if (!await requireAccount(context) || !context.mounted) return;
        context.push(AppRoutes.notifications);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: theme.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.navy.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                color: AppColors.navy,
                size: context.sp(21),
              ),
            ),
            if (hasCount)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: context.sp(16),
                    minHeight: context.sp(16),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.error,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: context.sp(9),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}