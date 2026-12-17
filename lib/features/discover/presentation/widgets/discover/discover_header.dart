import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_delivery_location_bottom_sheet.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';

class DiscoverHeader extends StatefulWidget {
  const DiscoverHeader({super.key});

  @override
  State<DiscoverHeader> createState() => _DiscoverHeaderState();
}

class _DiscoverHeaderState extends State<DiscoverHeader>
    with WidgetsBindingObserver {
  String? _location;
  bool _isOpeningLocationSheet = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadLocation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _loadLocation() {
    if (!mounted) {
      return;
    }

    final String? location = AppPreferences.getSelectedFullAddress();

    final String? normalizedLocation = location?.trim().isNotEmpty == true
        ? location!.trim()
        : null;

    if (_location == normalizedLocation) {
      return;
    }

    setState(() {
      _location = normalizedLocation;
    });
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
      await AppDeliveryLocationBottomSheet.show(
        context,
        onAddAddress: () async {
          await context.push<void>(AppRoutes.addAddress);
        },
        onUseLiveLocation: (prefill) async {
          final saved =
              await context.push(AppRoutes.addAddress, extra: prefill);
          if (!context.mounted) return;
          if (saved == true) {
            context.read<DiscoverBloc>().add(const DiscoverInitialLoaded());
          }
        },
        onAddressSelected: (address) {
          if (address == null || !context.mounted) {
            return;
          }

          context.read<DiscoverBloc>().add(const DiscoverInitialLoaded());
        },
      );

      if (!mounted) {
        return;
      }

      _loadLocation();
    } finally {
      _isOpeningLocationSheet = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String locationText = _location?.isNotEmpty == true
        ? _location!
        : 'Select your location';

    return GestureDetector(
      onTap: _openLocationSheet,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppLogo(),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Browse',
                  style: TextStyle(
                    fontSize: context.sp(20),
                    fontWeight: FontWeight.bold,
                    color: context.appTheme.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: context.sp(14),
                      color: context.appTheme.error,
                    ),
                    SizedBox(width: context.wp(1)),
                    Expanded(
                      child: Text(
                        locationText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(width: context.wp(1)),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: context.sp(20),
                      color: context.appTheme.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
