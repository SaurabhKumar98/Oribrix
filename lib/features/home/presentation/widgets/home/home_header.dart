import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';

Widget homeHeader(
  BuildContext context, {
  required List<SiteAddress> addresses,
  String notificationCount = '0',
}) {
  return _HomeHeader(
    addresses: addresses,
    notificationCount: notificationCount,
  );
}

class _HomeHeader extends StatefulWidget {
  final List<SiteAddress> addresses;
  final String notificationCount;

  const _HomeHeader({required this.addresses, required this.notificationCount});

  @override
  State<_HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<_HomeHeader> {
  OverlayEntry? _addressOverlay;

  SiteAddress? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _setSelectedAddress();
  }

  @override
  void didUpdateWidget(covariant _HomeHeader oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.addresses != widget.addresses) {
      _setSelectedAddress();
    }
  }

  void _setSelectedAddress() {
    if (widget.addresses.isEmpty) {
      _selectedAddress = null;
      return;
    }

    SiteAddress? selectedFromApi;

    for (final address in widget.addresses) {
      if (address.isSelect == true) {
        selectedFromApi = address;
        break;
      }
    }

    _selectedAddress = selectedFromApi ?? widget.addresses.first;
  }

  @override
  void dispose() {
    _addressOverlay?.remove();
    _addressOverlay = null;

    super.dispose();
  }

  void _toggleAddressOverlay() {
    if (!mounted) return;

    final HomeState homeState = context.read<HomeBloc>().state;

    if (homeState.isUpdatingAddress) {
      return;
    }

    if (_addressOverlay != null) {
      _removeAddressOverlay();
    } else {
      _showAddressOverlay();
    }
  }

  void _showAddressOverlay() {
    if (!mounted) return;

    final RenderObject? renderObject = context.findRenderObject();

    if (renderObject is! RenderBox) {
      return;
    }

    final RenderBox renderBox = renderObject;

    final Offset position = renderBox.localToGlobal(Offset.zero);

    final double headerWidth = renderBox.size.width;
    final double headerHeight = renderBox.size.height;

    _addressOverlay = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeAddressOverlay,
                child: const SizedBox.expand(),
              ),
            ),

            Positioned(
              left: position.dx + context.wp(3),
              top: position.dy + headerHeight - context.hp(0.5),
              width: headerWidth - context.wp(6),
              child: Material(
                color: Colors.transparent,
                child: _addressDropdown(overlayContext),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_addressOverlay!);

    if (mounted) {
      setState(() {});
    }
  }

  void _removeAddressOverlay() {
    final OverlayEntry? overlay = _addressOverlay;

    _addressOverlay = null;

    overlay?.remove();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _selectAddress(SiteAddress item) async {
    if (!mounted) return;

    final HomeBloc homeBloc = context.read<HomeBloc>();

    if (homeBloc.state.isUpdatingAddress) {
      return;
    }

    if (_selectedAddress?.addressId == item.addressId) {
      _removeAddressOverlay();
      return;
    }

    setState(() {
      _selectedAddress = item;
    });

    _removeAddressOverlay();

    homeBloc.add(HomeAddressUpdated(item.addressId));
  }

  List<SiteAddress> get _sortedAddresses {
    final List<SiteAddress> addresses = List<SiteAddress>.from(
      widget.addresses,
    );

    addresses.sort((a, b) {
      if (a.isSelect == true && b.isSelect != true) {
        return -1;
      }

      if (a.isSelect != true && b.isSelect == true) {
        return 1;
      }

      return 0;
    });

    return addresses;
  }

  String _getSelectedAddressText() {
    final SiteAddress? address = _selectedAddress;

    if (address == null) {
      return 'Select address';
    }

    final String addressText = address.address.trim();
    final String city = address.city.trim();
    final String pinCode = address.pinCode.toString().trim();

    if (addressText.isNotEmpty && city.isNotEmpty && pinCode.isNotEmpty) {
      return '$addressText, $city - $pinCode';
    }

    if (addressText.isNotEmpty && city.isNotEmpty) {
      return '$addressText, $city';
    }

    if (addressText.isNotEmpty) {
      return addressText;
    }

    if (city.isNotEmpty && pinCode.isNotEmpty) {
      return '$city - $pinCode';
    }

    if (city.isNotEmpty) {
      return city;
    }

    if (pinCode.isNotEmpty) {
      return pinCode;
    }

    return 'Select address';
  }

  Future<void> _handleAddressTap() async {
    if (!mounted || context.read<HomeBloc>().state.isUpdatingAddress) {
      return;
    }

    if (widget.addresses.isEmpty) {
      final result = await context.push<bool>(AppRoutes.addAddress);

      if (!mounted) return;

      if (result == true) {
        context.read<HomeBloc>().add(const HomeInitialLoaded());
      }

      return;
    }

    _toggleAddressOverlay();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) =>
          previous.isUpdatingAddress != current.isUpdatingAddress,
      builder: (context, state) {
        final bool isUpdatingAddress = state.isUpdatingAddress;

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
                    onTap: isUpdatingAddress ? null : _handleAddressTap,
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
                        child: isUpdatingAddress
                            ? Padding(
                                padding: EdgeInsets.all(context.wp(3.2)),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: context.appTheme.white,
                                ),
                              )
                            : Icon(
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
                      onTap: isUpdatingAddress ? null : _handleAddressTap,
                      borderRadius: BorderRadius.circular(context.wp(2)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: context.hp(0.5),
                        ),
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
                                Flexible(
                                  child: Text(
                                    _getSelectedAddressText(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: context.sp(14),
                                      fontWeight: FontWeight.bold,
                                      height: 1.15,
                                      letterSpacing: -0.2,
                                      color: context.appTheme.black.withValues(
                                        alpha: 0.92,
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(width: context.wp(1)),

                                if (!isUpdatingAddress)
                                  AnimatedRotation(
                                    turns: _addressOverlay != null ? 0.5 : 0,
                                    duration: const Duration(milliseconds: 200),
                                    child: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: context.sp(19),
                                      color: context.appTheme.textSecondary,
                                    ),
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

                  // NOTIFICATION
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
      },
    );
  }

  Widget _addressDropdown(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: context.hp(65)),
      padding: EdgeInsets.all(context.wp(3)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(
          color: context.appTheme.border.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.black.withValues(alpha: 0.15),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose delivery address',
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w600,
                        color: context.appTheme.textPrimary,
                      ),
                    ),

                    SizedBox(height: context.hp(0.1)),

                    Text(
                      'Select an address for your delivery',
                      style: TextStyle(
                        fontSize: context.sp(10),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: context.hp(1)),

          Divider(height: 1, color: context.appTheme.border),

          SizedBox(height: context.hp(0.8)),

          // ADDRESSES
          if (_sortedAddresses.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: context.hp(2)),
              child: Center(
                child: Text(
                  'No delivery addresses available',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    color: context.appTheme.textSecondary,
                  ),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: context.hp(43)),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const ClampingScrollPhysics(),
                itemCount: _sortedAddresses.length,
                itemBuilder: (context, index) {
                  return _addressItem(context, _sortedAddresses[index]);
                },
              ),
            ),

          SizedBox(height: context.hp(0.5)),

          // ADD NEW ADDRESS
          InkWell(
            onTap: () async {
              _removeAddressOverlay();

              final result = await this.context.push<bool>(
                AppRoutes.addAddress,
              );

              if (!mounted) return;

              if (result == true) {
                this.context.read<HomeBloc>().add(const HomeInitialLoaded());
              }
            },
            borderRadius: BorderRadius.circular(context.radius(12)),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: context.hp(1.1),
                horizontal: context.wp(3),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(context.radius(12)),
                border: Border.all(
                  color: context.appTheme.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: context.sp(19),
                    color: context.appTheme.primary,
                  ),

                  SizedBox(width: context.wp(1.5)),

                  Text(
                    'Add New Address',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressItem(BuildContext context, SiteAddress item) {
    final bool isSelected = _selectedAddress?.addressId == item.addressId;

    final String addressType = item.addressType.trim().isNotEmpty
        ? item.addressType.trim()
        : 'Other';

    final String name = item.fullName.trim().isNotEmpty
        ? item.fullName.trim()
        : '';

    final String address = item.address.trim().isNotEmpty
        ? item.address.trim()
        : '';

    final String city = item.city.trim().isNotEmpty ? item.city.trim() : '';

    final String pinCode = item.pinCode.toString().trim();

    IconData icon;

    switch (addressType.toLowerCase()) {
      case 'home':
        icon = Icons.home_outlined;
        break;

      case 'work':
        icon = Icons.work_outline_rounded;
        break;

      default:
        icon = Icons.location_on_outlined;
    }

    return InkWell(
      onTap: () => _selectAddress(item),
      borderRadius: BorderRadius.circular(context.radius(12)),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: context.hp(0.8)),
        padding: EdgeInsets.all(context.wp(2.5)),
        decoration: BoxDecoration(
          color: isSelected
              ? context.appTheme.primary.withValues(alpha: 0.06)
              : context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(12)),
          border: Border.all(
            color: isSelected
                ? context.appTheme.primary.withValues(alpha: 0.45)
                : context.appTheme.border,
            width: isSelected ? 1.2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ADDRESS ICON
            Container(
              width: context.wp(10),
              height: context.wp(10),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected
                      ? context.appTheme.primary.withValues(alpha: 0.3)
                      : context.appTheme.border,
                ),
                borderRadius: BorderRadius.circular(context.radius(10)),
              ),
              child: Icon(
                icon,
                size: context.sp(19),
                color: isSelected
                    ? context.appTheme.primary
                    : context.appTheme.textSecondary,
              ),
            ),

            SizedBox(width: context.wp(2.5)),

            // ADDRESS DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          addressType,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      ),

                      if (isSelected) ...[
                        SizedBox(width: context.wp(1.5)),

                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(1.5),
                            vertical: context.hp(0.2),
                          ),
                          decoration: BoxDecoration(
                            color: context.appTheme.primary,
                            borderRadius: BorderRadius.circular(
                              context.radius(6),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_rounded,
                                size: context.sp(9),
                                color: context.appTheme.white,
                              ),
                              SizedBox(width: context.wp(0.5)),
                              Text(
                                'Selected',
                                style: TextStyle(
                                  fontSize: context.sp(8.5),
                                  fontWeight: FontWeight.w600,
                                  color: context.appTheme.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),

                  if (name.isNotEmpty) ...[
                    SizedBox(height: context.hp(0.2)),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w500,
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],

                  if (address.isNotEmpty) ...[
                    SizedBox(height: context.hp(0.25)),
                    Text(
                      address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],

                  if (city.isNotEmpty || pinCode.isNotEmpty) ...[
                    SizedBox(height: context.hp(0.15)),
                    Text(
                      [
                        if (city.isNotEmpty) city,
                        if (pinCode.isNotEmpty) pinCode,
                      ].join(' - '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(10.5),
                        fontWeight: FontWeight.w500,
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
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
      width: context.wp(13.5),
      height: context.wp(13.5),
      padding: EdgeInsets.all(context.wp(0.8)),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.appTheme.primary.withValues(alpha: 0.08),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.appTheme.white,
          border: Border.all(
            color: context.appTheme.primary.withValues(alpha: 0.12),
            width: 1,
          ),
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
