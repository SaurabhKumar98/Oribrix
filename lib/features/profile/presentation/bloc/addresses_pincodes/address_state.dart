import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_response_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

class AddressState extends Equatable {
  static final RegExp mobileRegex = RegExp(r'^[6-9][0-9]{9}$');
  static final RegExp pincodeRegex = RegExp(r'^[1-9][0-9]{5}$');
  static final RegExp nameRegex = RegExp(r'^[a-zA-Z ]+$');
  static final RegExp addressRegex = RegExp(r'^[a-zA-Z0-9\s,./#()\-]+$');
  static final RegExp houseNumberRegex = RegExp(r'^[a-zA-Z0-9\s,./#()\-]+$');

  final bool loading;
  final bool siteLoading;
  final bool isUpdatingAddress;
  final bool isLiveLocationUpdating;
  final bool success;

  final List<AddressModel> addresses;

  final List<SiteNameModel> sites;
  final SiteNameModel? selectedSite;

  final AddressModel? selectedAddress;

  final String fullName;
  final String mobile;
  final String alternateMobile;
  final String houseNumber;
  final String address;
  final String landmark;
  final String city;
  final String stateName;
  final String pincode;
  final String type;
  final double? latitude;
  final double? longitude;

  final String fullNameError;
  final String mobileError;
  final String alternateMobileError;
  final String houseNumberError;
  final String addressError;
  final String landmarkError;
  final String cityError;
  final String stateError;
  final String pincodeError;
  final String typeError;

  final String? errorMessage;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const AddressState({
    this.loading = false,
    this.siteLoading = false,
    this.success = false,
    this.isUpdatingAddress = false,
    this.isLiveLocationUpdating = false,
    this.addresses = const [],
    this.sites = const [],
    this.selectedSite,
    this.selectedAddress,
    this.fullName = '',
    this.mobile = '',
    this.alternateMobile = '',
    this.houseNumber = '',
    this.address = '',
    this.landmark = '',
    this.city = '',
    this.stateName = '',
    this.pincode = '',
    this.type = 'Home',
    this.latitude,
    this.longitude,
    this.fullNameError = '',
    this.mobileError = '',
    this.alternateMobileError = '',
    this.houseNumberError = '',
    this.addressError = '',
    this.landmarkError = '',
    this.cityError = '',
    this.stateError = '',
    this.pincodeError = '',
    this.typeError = '',
    this.errorMessage,
    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
  });

  String validateField({required String field, required String value}) {
    final input = value.trim();

    switch (field) {
      case 'fullName':
        if (input.isEmpty) return 'Name is required';
        if (input.length < 2 || !nameRegex.hasMatch(input)) {
          return 'Enter a valid name';
        }
        return '';

      case 'mobile':
        if (input.isEmpty) return 'Mobile number is required';
        if (!mobileRegex.hasMatch(input)) {
          return 'Enter a valid 10-digit mobile number';
        }
        return '';

      case 'alternateMobile':
        if (input.isEmpty) return '';
        if (!mobileRegex.hasMatch(input)) {
          return 'Enter a valid 10-digit mobile number';
        }
        return '';

      case 'houseNumber':
        if (input.isEmpty) {
          return 'House / building number is required';
        }
        if (!houseNumberRegex.hasMatch(input)) {
          return 'Enter a valid house / building number';
        }
        return '';

      case 'address':
        if (input.isEmpty) {
          return 'Address is required';
        }
        if (input.length < 5) {
          return 'Enter a valid address';
        }
        if (!addressRegex.hasMatch(input)) {
          return 'Enter a valid address';
        }
        return '';

      case 'landmark':
        if (input.isEmpty) {
          return 'Landmark is required';
        }
        if (input.length < 2) {
          return 'Enter a valid landmark';
        }
        return '';

      case 'city':
        if (input.isEmpty) {
          return 'City is required';
        }
        if (!nameRegex.hasMatch(input)) {
          return 'Enter a valid city';
        }
        return '';

      case 'state':
        if (input.isEmpty) {
          return 'State is required';
        }
        if (!nameRegex.hasMatch(input)) {
          return 'Enter a valid state';
        }
        return '';

      case 'pincode':
        if (input.isEmpty) {
          return 'Pincode is required';
        }
        if (!pincodeRegex.hasMatch(input)) {
          return 'Enter a valid 6-digit pincode';
        }
        return '';

      case 'type':
        if (input.isEmpty) {
          return 'Please select address type';
        }
        return '';

      default:
        return '';
    }
  }

  AddressState copyWith({
    bool? loading,
    bool? siteLoading,
    bool? success,
    bool? isUpdatingAddress,
    bool? isLiveLocationUpdating,
    List<AddressModel>? addresses,
    List<SiteNameModel>? sites,
    SiteNameModel? selectedSite,
    bool clearSelectedSite = false,
    AddressModel? selectedAddress,
    bool clearSelectedAddress = false,
    String? fullName,
    String? mobile,
    String? alternateMobile,
    String? houseNumber,
    String? address,
    String? landmark,
    String? city,
    String? stateName,
    String? pincode,
    String? type,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
    String? fullNameError,
    String? mobileError,
    String? alternateMobileError,
    String? houseNumberError,
    String? addressError,
    String? landmarkError,
    String? cityError,
    String? stateError,
    String? pincodeError,
    String? typeError,
    String? errorMessage,
    bool clearError = false,
    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return AddressState(
      loading: loading ?? this.loading,
      siteLoading: siteLoading ?? this.siteLoading,
      success: success ?? this.success,
      isUpdatingAddress: isUpdatingAddress ?? this.isUpdatingAddress,
      isLiveLocationUpdating:
          isLiveLocationUpdating ?? this.isLiveLocationUpdating,
      addresses: addresses ?? this.addresses,
      sites: sites ?? this.sites,
      selectedSite: clearSelectedSite
          ? null
          : selectedSite ?? this.selectedSite,
      selectedAddress: clearSelectedAddress
          ? null
          : selectedAddress ?? this.selectedAddress,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      alternateMobile: alternateMobile ?? this.alternateMobile,
      houseNumber: houseNumber ?? this.houseNumber,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      pincode: pincode ?? this.pincode,
      type: type ?? this.type,
      latitude: clearCoordinates ? null : latitude ?? this.latitude,
      longitude: clearCoordinates ? null : longitude ?? this.longitude,
      fullNameError: fullNameError ?? this.fullNameError,
      mobileError: mobileError ?? this.mobileError,
      alternateMobileError: alternateMobileError ?? this.alternateMobileError,
      houseNumberError: houseNumberError ?? this.houseNumberError,
      addressError: addressError ?? this.addressError,
      landmarkError: landmarkError ?? this.landmarkError,
      cityError: cityError ?? this.cityError,
      stateError: stateError ?? this.stateError,
      pincodeError: pincodeError ?? this.pincodeError,
      typeError: typeError ?? this.typeError,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    siteLoading,
    success,
    isUpdatingAddress,
    isLiveLocationUpdating,
    addresses,
    sites,
    selectedSite,
    selectedAddress,
    fullName,
    mobile,
    alternateMobile,
    houseNumber,
    address,
    landmark,
    city,
    stateName,
    pincode,
    type,
    latitude,
    longitude,
    fullNameError,
    mobileError,
    alternateMobileError,
    houseNumberError,
    addressError,
    landmarkError,
    cityError,
    stateError,
    pincodeError,
    typeError,
    errorMessage,
    page,
    hasMore,
    isPaginationLoading,
  ];
}
