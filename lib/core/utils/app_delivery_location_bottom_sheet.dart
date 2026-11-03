import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_prefill.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_response_model.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';

class AppDeliveryLocationBottomSheet extends StatefulWidget {
  const AppDeliveryLocationBottomSheet({
    super.key,
    this.onAddAddress,
    this.onUseLiveLocation,
    this.onAddressSelected,
  });

  final Future<void> Function()? onAddAddress;
  final Future<void> Function(AddAddressPrefill prefill)? onUseLiveLocation;
  final ValueChanged<AddressModel?>? onAddressSelected;

  static bool _isShowing = false;

  static Future<AddressModel?> show(
    BuildContext context, {
    Future<void> Function()? onAddAddress,
    Future<void> Function(AddAddressPrefill prefill)? onUseLiveLocation,
    ValueChanged<AddressModel?>? onAddressSelected,
  }) async {
    if (_isShowing) {
      return null;
    }

    if (!context.mounted) {
      return null;
    }

    _isShowing = true;

    final hasSavedLocation = AppPreferences.hasSelectedLocation();

    try {
      return await showModalBottomSheet<AddressModel?>(
        context: context,
        isScrollControlled: true,
        isDismissible: hasSavedLocation,
        enableDrag: hasSavedLocation,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.55),
        useSafeArea: false,
        builder: (_) {
          return BlocProvider(
            create: (_) => sl<AddressBloc>()..add(const AddressInitialLoaded()),
            child: AppDeliveryLocationBottomSheet(
              onAddAddress: onAddAddress,
              onUseLiveLocation: onUseLiveLocation,
              onAddressSelected: onAddressSelected,
            ),
          );
        },
      );
    } finally {
      _isShowing = false;
    }
  }

  @override
  State<AppDeliveryLocationBottomSheet> createState() =>
      _AppDeliveryLocationBottomSheetState();
}

class _AppDeliveryLocationBottomSheetState
    extends State<AppDeliveryLocationBottomSheet>
    with WidgetsBindingObserver {
  AddressModel? _selectedAddress;

  Position? _currentPosition;

  String _currentLocationAddress = '';

  bool _isLocationEnabled = false;
  bool _isFetchingLocation = false;
  bool _isAddingAddress = false;

  String? _locationError;
  String? _savedAddressError;

  String? _selectedAddressId;
  String? _failedAddressId;

  bool _isLocationServiceEnabled = true;

  bool _isWaitingForLocationSettings = false;
  bool _isWaitingForAppSettings = false;

  bool _hasCheckedInitialLocation = false;
  bool _hasCheckedSettingsReturn = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _initializeLocation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      return;
    }

    if (_isWaitingForLocationSettings || _isWaitingForAppSettings) {
      _isWaitingForLocationSettings = false;
      _isWaitingForAppSettings = false;

      _checkLocationAfterSettings();
    }
  }

  Future<void> _initializeLocation() async {
    if (_hasCheckedInitialLocation) {
      return;
    }

    _hasCheckedInitialLocation = true;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!mounted) {
      return;
    }

    setState(() {
      _isLocationServiceEnabled = serviceEnabled;
    });

    final isUsingCurrentLocation = AppPreferences.isUsingCurrentLocation();

    if (!isUsingCurrentLocation) {
      return;
    }

    if (!serviceEnabled) {
      setState(() {
        _isLocationEnabled = false;
        _locationError = null;
      });

      return;
    }

    await _fetchCurrentLocation();
  }

  Future<void> _checkLocationAfterSettings() async {
    if (_hasCheckedSettingsReturn) {
      return;
    }

    _hasCheckedSettingsReturn = true;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!mounted) {
      return;
    }

    if (!serviceEnabled) {
      setState(() {
        _isLocationServiceEnabled = false;
        _isLocationEnabled = false;
        _isFetchingLocation = false;
        _locationError = 'Please enable location to continue.';
      });

      return;
    }

    setState(() {
      _isLocationServiceEnabled = true;
      _locationError = null;
    });

    await _fetchCurrentLocation();
  }

  bool _hasSelectedLocation() {
    return AppPreferences.hasSelectedLocation();
  }

  Future<void> _enableCurrentLocation() async {
    if (_isFetchingLocation) {
      return;
    }

    _hasCheckedSettingsReturn = false;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLocationServiceEnabled = false;
        _isLocationEnabled = false;
        _locationError = null;
      });

      _isWaitingForLocationSettings = true;

      await Geolocator.openLocationSettings();

      return;
    }

    await _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    if (_isFetchingLocation) {
      return;
    }

    if (mounted) {
      setState(() {
        _isFetchingLocation = true;
        _locationError = null;
      });
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) {
          return;
        }

        setState(() {
          _isLocationServiceEnabled = false;
          _isLocationEnabled = false;
          _isFetchingLocation = false;
        });

        return;
      }

      if (mounted) {
        setState(() {
          _isLocationServiceEnabled = true;
        });
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        if (!mounted) {
          return;
        }

        setState(() {
          _isFetchingLocation = false;
          _locationError = 'Location permission was denied.';
        });

        return;
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _isFetchingLocation = false;
            _locationError =
                'Location permission is disabled. Enable it from settings.';
          });
        }

        _hasCheckedSettingsReturn = false;
        _isWaitingForAppSettings = true;

        await Geolocator.openAppSettings();

        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      String locationAddress = 'Current location';

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          locationAddress = _buildCurrentLocationAddress(placemarks.first);
        }
      } catch (_) {
        locationAddress = 'Current location';
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _currentPosition = position;
        _currentLocationAddress = locationAddress;
        _isLocationServiceEnabled = true;
        _isLocationEnabled = true;
        _isFetchingLocation = false;
        _locationError = null;
      });
    } on MissingPluginException {
      if (!mounted) {
        return;
      }

      setState(() {
        _isFetchingLocation = false;
        _locationError =
            'Location plugin is not initialized. Stop the app and run it again.';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isFetchingLocation = false;
        _locationError = 'Unable to fetch your current location.';
      });
    }
  }

  String _getUserFriendlyError(String error) {
    final message = error.toLowerCase();

    if (message.contains('404')) {
      return 'Unable to select this address. Please try again.';
    }

    if (message.contains('401') || message.contains('403')) {
      return 'Your session has expired. Please login again.';
    }

    if (message.contains('400')) {
      return 'Unable to process this address. Please try again.';
    }

    if (message.contains('500') ||
        message.contains('502') ||
        message.contains('503') ||
        message.contains('504')) {
      return 'Something went wrong. Please try again later.';
    }

    if (message.contains('timeout') ||
        message.contains('connection') ||
        message.contains('network')) {
      return 'Please check your internet connection and try again.';
    }

    return 'Unable to select the location. Please try again.';
  }

  Future<void> _selectCurrentLocation() async {
    if (_isFetchingLocation) {
      return;
    }

    final openAddAddress = widget.onUseLiveLocation;

    if (openAddAddress == null) {
      setState(() {
        _locationError = 'Unable to open add address.';
      });
      return;
    }

    try {
      // Fetch GPS first if needed, then open Add Address with prefill.
      // Do NOT pop the sheet before push — that races with go_router and
      // drops navigation (sheet closes, Add Address never opens).
      if (_currentPosition == null) {
        await _enableCurrentLocation();
        if (!mounted || _currentPosition == null) {
          return;
        }
      }

      final position = _currentPosition!;

      setState(() {
        _isFetchingLocation = true;
        _locationError = null;
        _savedAddressError = null;
      });

      final prefill = await _buildLiveLocationPrefill(position);

      if (!mounted) {
        return;
      }

      setState(() {
        _isFetchingLocation = false;
      });

      // Same as "Add address": push on top, keep sheet underneath.
      await openAddAddress(prefill);

      if (!mounted) {
        return;
      }

      context.read<AddressBloc>().add(const AddressInitialLoaded());
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isFetchingLocation = false;
        _locationError = _getUserFriendlyError(e.toString());
      });
    }
  }

  Future<AddAddressPrefill> _buildLiveLocationPrefill(Position position) async {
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

        // House / building number left blank for the user.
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
      address = _currentLocationAddress.isNotEmpty
          ? _currentLocationAddress
          : 'Current location';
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

  Future<void> _selectAddress(AddressModel address) async {
    if (!mounted || _selectedAddressId != null) {
      return;
    }

    final bloc = context.read<AddressBloc>();

    try {
      setState(() {
        _savedAddressError = null;
        _failedAddressId = null;
        _selectedAddressId = address.addressId;
      });

      bloc.add(HomeAddressUpdated(address.addressId));

      final state = await bloc.stream.firstWhere(
        (state) => !state.isUpdatingAddress,
      );

      if (!mounted) {
        return;
      }

      if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
        setState(() {
          _selectedAddressId = null;
          _failedAddressId = address.addressId;
          _savedAddressError = _getUserFriendlyError(state.errorMessage!);
        });

        return;
      }

      final latitude = AppPreferences.getSelectedLatitude() ?? 0.0;
      final longitude = AppPreferences.getSelectedLongitude() ?? 0.0;

      await AppPreferences.saveLocation(
        addressId: address.addressId,
        fullAddress: address.address,
        stage: address.siteName,
        area: address.city,
        latitude: latitude,
        longitude: longitude,
      );

      setState(() {
        _selectedAddress = address;
        _selectedAddressId = address.addressId;
        _failedAddressId = null;
        _savedAddressError = null;
      });

      widget.onAddressSelected?.call(address);

      if (mounted) {
        Navigator.of(context).pop(address);
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedAddressId = null;
        _failedAddressId = address.addressId;
        _savedAddressError = _getUserFriendlyError(e.toString());
      });
    }
  }

  Future<void> _addNewAddress() async {
    if (!mounted || _isAddingAddress) {
      return;
    }

    final callback = widget.onAddAddress;

    if (callback == null) {
      return;
    }

    setState(() {
      _isAddingAddress = true;
    });

    try {
      await callback();

      if (!mounted) {
        return;
      }

      context.read<AddressBloc>().add(const AddressInitialLoaded());
    } catch (_) {
      // Keep the bottom sheet open if navigation fails.
    } finally {
      if (!mounted) {
        return;
      }

      setState(() {
        _isAddingAddress = false;
      });
    }
  }

  String _extractStage(String fullAddress) {
    if (fullAddress.trim().isEmpty ||
        fullAddress.trim().toLowerCase() == 'current location') {
      return '';
    }

    final parts = fullAddress
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return parts.isNotEmpty ? parts.first : '';
  }

  String _extractArea(String fullAddress) {
    if (fullAddress.trim().isEmpty ||
        fullAddress.trim().toLowerCase() == 'current location') {
      return '';
    }

    final parts = fullAddress
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return parts.length > 1 ? parts[1] : '';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final hasSelectedLocation = _hasSelectedLocation();

    return PopScope(
      canPop: hasSelectedLocation,
      onPopInvokedWithResult: (didPop, result) {},
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: EdgeInsets.only(top: context.hp(4.2)),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.75,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(context.radius(24)),
                  topRight: Radius.circular(context.radius(24)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: context.hp(1.5)),
                  _buildHeader(context),
                  SizedBox(height: context.hp(1)),
                  Expanded(
                    child: BlocBuilder<AddressBloc, AddressState>(
                      builder: (context, state) {
                        final addresses = state.addresses;

                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            context.wp(5),
                            context.hp(0.5),
                            context.wp(5),
                            context.hp(3),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLocationActionCard(context),
                              if (addresses.isNotEmpty) ...[
                                SizedBox(height: context.hp(2.8)),
                                _buildSavedAddressTitle(context),
                                SizedBox(height: context.hp(1)),
                                ...addresses.map(
                                  (address) => Padding(
                                    padding: EdgeInsets.only(
                                      bottom: context.hp(1),
                                    ),
                                    child: _buildAddressCard(context, address),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (hasSelectedLocation)
              Positioned(
                top: -context.hp(2),
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: context.wp(11.5),
                      height: context.wp(11.5),
                      decoration: BoxDecoration(
                        color: context.appTheme.black.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: context.appTheme.black.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: context.sp(21),
                        color: context.appTheme.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
      child: Text(
        'Select delivery location',
        style: TextStyle(
          fontSize: context.sp(17),
          fontWeight: FontWeight.w700,
          color: context.appTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildLocationActionCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(15)),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            color: context.appTheme.shadow.withValues(alpha: 0.05),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCurrentLocationTile(context),
          Container(
            height: 1,
            color: context.appTheme.border.withValues(alpha: 0.5),
          ),
          _buildAddAddressTile(context),
        ],
      ),
    );
  }

  Widget _buildCurrentLocationTile(BuildContext context) {
    final hasLocation = _currentPosition != null;

    return InkWell(
      // One tap: fetch GPS if needed, then open Add Address with prefill.
      onTap: _isFetchingLocation ? null : _selectCurrentLocation,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(context.radius(16)),
        topRight: Radius.circular(context.radius(16)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: context.wp(4),
          right: context.wp(4),
          bottom: context.hp(1),
          top: context.hp(2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.my_location_rounded,
              size: context.sp(20),
              color: context.appTheme.darkGreen,
            ),
            SizedBox(width: context.wp(3)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Use current location',
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.darkGreen,
                          ),
                        ),
                      ),
                      if (!_isLocationServiceEnabled && !_isFetchingLocation)
                        _buildEnableButton(context),
                    ],
                  ),
                  SizedBox(height: context.hp(0.25)),
                  Text(
                    hasLocation
                        ? _currentLocationAddress.isEmpty
                              ? 'Current location'
                              : _currentLocationAddress
                        : 'Using your current location',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                  if (_isFetchingLocation)
                    Padding(
                      padding: EdgeInsets.only(top: context.hp(1)),
                      child: Row(
                        children: [
                          SizedBox(
                            width: context.wp(3.5),
                            height: context.wp(3.5),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.appTheme.primary,
                            ),
                          ),
                          SizedBox(width: context.wp(2)),
                          Text(
                            'Fetching your location...',
                            style: TextStyle(
                              fontSize: context.sp(10),
                              color: context.appTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_locationError != null)
                    Padding(
                      padding: EdgeInsets.only(top: context.hp(0.8)),
                      child: Text(
                        _locationError!,
                        style: TextStyle(
                          fontSize: context.sp(9.5),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.error,
                          height: 1.3,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnableButton(BuildContext context) {
    return GestureDetector(
      onTap: _isFetchingLocation ? null : _enableCurrentLocation,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(3),
          vertical: context.hp(0.75),
        ),
        decoration: BoxDecoration(
          color: context.appTheme.error,
          borderRadius: BorderRadius.circular(context.radius(8)),
        ),
        child: Text(
          'Enable',
          style: TextStyle(
            fontSize: context.sp(10),
            fontWeight: FontWeight.w600,
            color: context.appTheme.white,
          ),
        ),
      ),
    );
  }

  Widget _buildAddAddressTile(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _addNewAddress();
        },
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(context.radius(16)),
          bottomRight: Radius.circular(context.radius(16)),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: context.wp(4),
            right: context.wp(4),
            bottom: context.hp(1.5),
            top: context.hp(1),
          ),
          child: Row(
            children: [
              Icon(
                Icons.add_rounded,
                size: context.sp(21),
                color: context.appTheme.darkGreen,
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Text(
                  'Add new address',
                  style: TextStyle(
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.darkGreen,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: context.sp(15),
                color: context.appTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSavedAddressTitle(BuildContext context) {
    return Text(
      'Saved Addresses',
      style: TextStyle(
        fontSize: context.sp(13),
        fontWeight: FontWeight.w500,
        color: context.appTheme.textSecondary,
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, AddressModel address) {
    final isLoading = _selectedAddressId == address.addressId;

    final isSelected =
        isLoading || _selectedAddress?.addressId == address.addressId;

    final showError =
        _failedAddressId == address.addressId && _savedAddressError != null;

    return InkWell(
      onTap: _selectedAddressId != null ? null : () => _selectAddress(address),
      borderRadius: BorderRadius.circular(context.radius(14)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: EdgeInsets.all(context.wp(4)),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: isSelected
              ? Border.all(
                  color: context.appTheme.primary.withValues(alpha: 0.45),
                  width: 1,
                )
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: context.wp(10),
              height: context.wp(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? context.appTheme.primary.withValues(alpha: 0.10)
                    : context.appTheme.border.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(context.radius(10)),
              ),
              child: Icon(
                _getAddressIcon(address.addressType),
                size: context.sp(18),
                color: isSelected
                    ? context.appTheme.primary
                    : context.appTheme.textSecondary,
              ),
            ),
            SizedBox(width: context.wp(3)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.siteName.trim().isNotEmpty
                        ? address.siteName
                        : address.addressType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w600,
                      color: context.appTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.hp(0.25)),
                  Text(
                    address.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      height: 1.35,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                  if (address.landmark.trim().isNotEmpty) ...[
                    SizedBox(height: context.hp(0.3)),
                    Text(
                      address.landmark,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(12),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                  SizedBox(height: context.hp(0.5)),
                  Text(
                    '${address.city}, ${address.state} - ${address.pinCode}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                  if (isLoading)
                    Padding(
                      padding: EdgeInsets.only(top: context.hp(0.8)),
                      child: Row(
                        children: [
                          SizedBox(
                            width: context.wp(3.5),
                            height: context.wp(3.5),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.appTheme.primary,
                            ),
                          ),
                          SizedBox(width: context.wp(2)),
                          Text(
                            'Selecting address...',
                            style: TextStyle(
                              fontSize: context.sp(9.5),
                              color: context.appTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (showError)
                    Padding(
                      padding: EdgeInsets.only(top: context.hp(0.8)),
                      child: Text(
                        _savedAddressError!,
                        style: TextStyle(
                          fontSize: context.sp(9.5),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.error,
                          height: 1.3,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (isSelected) ...[
              SizedBox(width: context.wp(2)),
              Icon(
                Icons.check_circle_rounded,
                size: context.sp(20),
                color: context.appTheme.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getAddressIcon(String type) {
    switch (type.toLowerCase()) {
      case 'home':
        return Icons.home_rounded;
      case 'office':
      case 'work':
        return Icons.business_rounded;
      case 'site':
        return Icons.location_city_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  String _buildCurrentLocationAddress(Placemark place) {
    final street = (place.street ?? '').trim();
    final name = (place.name ?? '').trim();

    final subLocality = (place.subLocality ?? '').trim();
    final subAdministrativeArea = (place.subAdministrativeArea ?? '').trim();
    final locality = (place.locality ?? '').trim();
    final administrativeArea = (place.administrativeArea ?? '').trim();
    final postalCode = (place.postalCode ?? '').trim();
    final country = (place.country ?? '').trim();

    final stageOrStreet = street.isNotEmpty ? street : name;

    final parts = <String>[];

    if (stageOrStreet.isNotEmpty) {
      parts.add(stageOrStreet);
    }

    if (subLocality.isNotEmpty &&
        subLocality.toLowerCase() != stageOrStreet.toLowerCase()) {
      parts.add(subLocality);
    }

    if (subAdministrativeArea.isNotEmpty &&
        subAdministrativeArea.toLowerCase() != locality.toLowerCase()) {
      parts.add('$subAdministrativeArea Division');
    }

    if (locality.isNotEmpty) {
      parts.add(locality);
    }

    if (administrativeArea.isNotEmpty) {
      parts.add(administrativeArea);
    }

    if (postalCode.isNotEmpty) {
      parts.add(postalCode);
    }

    if (country.isNotEmpty) {
      parts.add(country);
    }

    return parts.isEmpty ? 'Current location' : parts.join(', ');
  }
}
