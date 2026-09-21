import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_delivery_location_bottom_sheet.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';

Widget homeHeader(BuildContext context, {String notificationCount = '0'}) {
  return _HomeHeader(notificationCount: notificationCount);
}

class _HomeHeader extends StatefulWidget {
  final String notificationCount;

  const _HomeHeader({required this.notificationCount});

  @override
  State<_HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<_HomeHeader> {
  String _selectedLocation = 'Select address';

  @override
  void initState() {
    super.initState();

    _loadSavedLocation();
    // _checkLocalLocation();
  }

  void _loadSavedLocation() {
    final String? localAddress = AppPreferences.getSelectedFullAddress();

    if (localAddress != null && localAddress.trim().isNotEmpty) {
      _selectedLocation = localAddress.trim();
    } else {
      _selectedLocation = 'Select address';
    }
  }

  // Future<void> _checkLocalLocation() async {
  //   final String? localAddress = AppPreferences.getSelectedFullAddress();

  //   if (localAddress != null && localAddress.trim().isNotEmpty) {
  //     return;
  //   }

  //   if (!mounted) return;

  //   await Future<void>.delayed(const Duration(milliseconds: 300));

  //   if (!mounted) return;

  //   final result = await AppDeliveryLocationBottomSheet.show(
  //     context,
  //     onAddAddress: () => context.push(AppRoutes.addAddress),
  //   );

  //   if (!mounted) return;

  //   _refreshSavedLocation(result);
  // }

  void _refreshSavedLocation(dynamic address) {
    final String? localAddress = AppPreferences.getSelectedFullAddress();

    setState(() {
      if (localAddress != null && localAddress.trim().isNotEmpty) {
        _selectedLocation = localAddress.trim();
      } else if (address != null && address.address.trim().isNotEmpty) {
        _selectedLocation = address.address.trim();
      } else {
        _selectedLocation = 'Select address';
      }
    });
  }

  Future<void> _handleLocationTap() async {
    if (!mounted) return;

    final result = await AppDeliveryLocationBottomSheet.show(
      context,
      onAddAddress: () => context.push(AppRoutes.addAddress),
      onAddressSelected: (address) {
        if (address == null || !context.mounted) {
          return;
        }

        context.read<HomeBloc>().add(const HomeRefreshed());
      },
    );

    if (!mounted) return;

    _refreshSavedLocation(result);
  }

  String _getLocationText() {
    final String? localAddress = AppPreferences.getSelectedFullAddress();

    if (localAddress != null && localAddress.trim().isNotEmpty) {
      return localAddress.trim();
    }

    return _selectedLocation;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(1.3),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.wp(5)),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: context.hp(2)),
          Row(
            children: [
              InkWell(
                onTap: _handleLocationTap,
                borderRadius: BorderRadius.circular(context.wp(8)),
                child: Container(
                  width: context.wp(13),
                  height: context.wp(13),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    margin: EdgeInsets.all(context.wp(2)),
                    decoration: BoxDecoration(
                      color: context.appTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      size: context.sp(21),
                      color: context.appTheme.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: InkWell(
                  onTap: _handleLocationTap,
                  borderRadius: BorderRadius.circular(context.wp(2)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: context.hp(0.5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivering to',
                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                        SizedBox(height: context.hp(0.25)),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _getLocationText(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: context.sp(13),
                                  fontWeight: FontWeight.w600,
                                  color: context.appTheme.black.withValues(
                                    alpha: 0.92,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: context.wp(1)),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: context.sp(19),
                              color: context.appTheme.textSecondary,
                            ),
                          ],
                        ),
                        SizedBox(height: context.hp(0.2)),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.wp(2.5)),
              _topIcon(
                context,
                icon: Icons.notifications_none_rounded,
                count: widget.notificationCount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _topIcon(
  BuildContext context, {
  required IconData icon,
  required String count,
}) {
  return InkWell(
    onTap: () {
      context.push(AppRoutes.notifications);
    },
    borderRadius: BorderRadius.circular(context.wp(7)),
    child: Container(
      width: context.wp(13),
      height: context.wp(13),
      padding: EdgeInsets.all(context.wp(0.8)),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.appTheme.primary.withValues(alpha: 0.08),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.appTheme.white,
          boxShadow: [
            BoxShadow(
              color: context.appTheme.primary.withValues(alpha: 0.14),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: context.sp(21), color: context.appTheme.black),
            if (count != '0' && count.isNotEmpty)
              Positioned(
                top: context.wp(1),
                right: context.wp(1),
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: context.wp(4),
                    minHeight: context.wp(4),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(1),
                    vertical: context.hp(0.15),
                  ),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      count,
                      style: TextStyle(
                        fontSize: context.sp(8),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
