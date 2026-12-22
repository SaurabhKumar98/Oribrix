import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_prefill.dart';

Future<void> showAddressBottomSheet(
  BuildContext context, {
  required List<CartAddressModel> addresses,
  required Future<List<CartAddressModel>> Function() loadAddresses,
  required Function(CartAddressModel) onSelect,
  required VoidCallback onAddAddress,
  required Future<void> Function(AddAddressPrefill prefill) onUseLiveLocation,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radius(10)),
      ),
    ),
    builder: (_) {
      return _AddressBottomSheetBody(
        addresses: addresses,
        loadAddresses: loadAddresses,
        onSelect: onSelect,
        onAddAddress: onAddAddress,
        onUseLiveLocation: onUseLiveLocation,
      );
    },
  );
}

class _AddressBottomSheetBody extends StatefulWidget {
  final List<CartAddressModel> addresses;
  final Future<List<CartAddressModel>> Function() loadAddresses;
  final Function(CartAddressModel) onSelect;
  final VoidCallback onAddAddress;
  final Future<void> Function(AddAddressPrefill prefill) onUseLiveLocation;

  const _AddressBottomSheetBody({
    required this.addresses,
    required this.loadAddresses,
    required this.onSelect,
    required this.onAddAddress,
    required this.onUseLiveLocation,
  });

  @override
  State<_AddressBottomSheetBody> createState() =>
      _AddressBottomSheetBodyState();
}

class _AddressBottomSheetBodyState extends State<_AddressBottomSheetBody> {
  bool _isFetchingLiveLocation = false;
  late List<CartAddressModel> _addresses;

  @override
  void initState() {
    super.initState();
    _addresses = widget.addresses;
    _reloadAddresses();
  }

  Future<void> _reloadAddresses() async {
    try {
      final latest = await widget.loadAddresses();
      if (!mounted) return;
      setState(() => _addresses = latest);
    } catch (_) {}
  }

  Future<void> _handleLiveLocation() async {
    if (_isFetchingLiveLocation) return;

    setState(() => _isFetchingLiveLocation = true);

    try {
      final prefill = await _fetchLiveLocationPrefill();
      if (!mounted) return;

      // Do not pop before push — closing the sheet first races with go_router
      // and drops Add Address navigation.
      await widget.onUseLiveLocation(prefill);
      await _reloadAddresses();
    } catch (e) {
      if (!mounted) return;
      AppToast.error(context, e.toString());
    } finally {
      if (mounted) {
        setState(() => _isFetchingLiveLocation = false);
      }
    }
  }

  Future<AddAddressPrefill> _fetchLiveLocationPrefill() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      throw Exception('Please turn on location services and try again.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission was denied.');
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      throw Exception(
        'Location permission is disabled. Enable it from settings.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    var address = '';
    var landmark = '';
    var city = '';
    var state = '';
    var pincode = '';

    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;

        // Do NOT use subThoroughfare / name as house number — user fills that.
        address = [
          if ((p.thoroughfare ?? '').trim().isNotEmpty) p.thoroughfare!.trim(),
          if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
        ].join(', ');

        if (address.isEmpty) {
          address = [
            if ((p.name ?? '').trim().isNotEmpty) p.name!.trim(),
            if ((p.street ?? '').trim().isNotEmpty) p.street!.trim(),
          ].where((e) => e.isNotEmpty).join(', ');
        }

        landmark = (p.subLocality ?? '').trim().isNotEmpty
            ? p.subLocality!.trim()
            : ((p.name ?? '').trim().isNotEmpty
                  ? p.name!.trim()
                  : 'Near current location');

        city = (p.locality ?? '').trim();
        if (city.isEmpty) {
          city = (p.subAdministrativeArea ?? '').trim();
        }

        state = (p.administrativeArea ?? '').trim();
        pincode = (p.postalCode ?? '').trim();
      }
    } catch (_) {}

    if (address.isEmpty) {
      address = 'Current location';
    }
    if (landmark.isEmpty) {
      landmark = 'Near current location';
    }

    return AddAddressPrefill(
      address: address,
      landmark: landmark,
      city: city,
      state: state,
      pincode: pincode,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Padding(
          padding: EdgeInsets.all(context.radius(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Delivery Address',
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: context.hp(2)),
              _actionRow(
                context,
                icon: Icons.my_location_rounded,
                label: _isFetchingLiveLocation
                    ? 'Fetching live location...'
                    : 'Use live location',
                subtitle: 'Auto-fill address from your GPS',
                loading: _isFetchingLiveLocation,
                onTap: _isFetchingLiveLocation ? null : _handleLiveLocation,
              ),
              SizedBox(height: context.hp(1.2)),
              _actionRow(
                context,
                icon: Icons.add,
                label: 'Add Address',
                onTap: _isFetchingLiveLocation
                    ? null
                    : () {
                        context.pop();
                        widget.onAddAddress();
                      },
              ),
              SizedBox(height: context.hp(2)),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: _addresses.length,
                  itemBuilder: (context, index) {
                    final address = _addresses[index];

                    return _addressCard(
                      context,
                      address: address,
                      onTap: _isFetchingLiveLocation
                          ? () {}
                          : () {
                              widget.onSelect(address);
                              context.pop();
                            },
                    );
                  },
                ),
              ),
              if (_isFetchingLiveLocation)
                Padding(
                  padding: EdgeInsets.only(top: context.hp(1)),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: theme.navy,
                    backgroundColor: theme.navy.withValues(alpha: 0.12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    String? subtitle,
    bool loading = false,
    VoidCallback? onTap,
  }) {
    final theme = context.appTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(15)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(3),
          vertical: context.hp(1.1),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radius(15)),
          border: Border.all(color: theme.border),
        ),
        child: Row(
          children: [
            SizedBox(
              height: context.wp(13),
              width: context.wp(13),
              child: loading
                  ? Center(
                      child: SizedBox(
                        width: context.wp(5),
                        height: context.wp(5),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: theme.darkGreen,
                        ),
                      ),
                    )
                  : Icon(icon, color: theme.darkGreen, size: context.sp(20)),
            ),
            SizedBox(width: context.wp(1)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w700,
                      color: theme.darkGreen,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: context.hp(0.2)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.primary,
              size: context.sp(22),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _addressCard(
  BuildContext context, {
  required CartAddressModel address,
  required VoidCallback onTap,
}) {
  final type = (address.addressType).toLowerCase();

  final IconData icon;
  final String typeLabel;

  switch (type) {
    case 'home':
      icon = Icons.home_outlined;
      typeLabel = 'Home';
      break;

    case 'work':
    case 'office':
      icon = Icons.work_outline;
      typeLabel = 'Work';
      break;

    case 'others':
      icon = Icons.location_on;
      typeLabel = 'Shop';
      break;

    default:
      icon = Icons.location_on_outlined;
      typeLabel = address.addressType;
  }

  final hasSite = address.siteId != null && address.siteId!.trim().isNotEmpty;
  final title = hasSite && address.siteName?.trim().isNotEmpty == true
      ? address.siteName!.trim()
      : (typeLabel.isNotEmpty ? typeLabel : address.address);

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(context.radius(15)),
    child: Container(
      margin: EdgeInsets.only(bottom: context.radius(10)),
      padding: EdgeInsets.all(context.radius(12)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(15)),
        border: Border.all(
          color: address.isSelect
              ? context.appTheme.primary
              : context.appTheme.border,
          width: address.isSelect ? 1.2 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: context.wp(10),
            width: context.wp(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appTheme.primary.withValues(alpha: 0.1),
            ),
            child: Icon(
              icon,
              color: context.appTheme.primary,
              size: context.sp(20),
            ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appTheme.textPrimary,
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.hp(0.5)),
                if (hasSite) ...[
                  Text(
                    typeLabel,
                    style: TextStyle(
                      color: context.appTheme.textSecondary,
                      fontSize: context.sp(10),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: context.hp(0.3)),
                ],
                Text(
                  '${address.address}, ${address.city}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appTheme.textSecondary,
                    fontSize: context.sp(11),
                  ),
                ),
                SizedBox(height: context.hp(0.2)),
                Text(
                  'Pincode: ${address.pinCode}',
                  style: TextStyle(
                    color: context.appTheme.textSecondary,
                    fontSize: context.sp(10),
                  ),
                ),
                if (address.fullName.trim().isNotEmpty ||
                    address.mobileNo.trim().isNotEmpty) ...[
                  SizedBox(height: context.hp(0.3)),
                  Text(
                    [
                      if (address.fullName.trim().isNotEmpty)
                        address.fullName.trim(),
                      if (address.mobileNo.trim().isNotEmpty)
                        '+91 ${address.mobileNo.trim()}',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.appTheme.textPrimary,
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (!address.recipientDetailsComplete) ...[
                  SizedBox(height: context.hp(0.45)),
                  Text(
                    'Add name and phone for delivery',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: context.wp(1)),
          Icon(
            Icons.chevron_right_rounded,
            color: context.appTheme.textSecondary,
            size: context.sp(21),
          ),
        ],
      ),
    ),
  );
}
