import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

class AddressState extends Equatable {
  final bool loading;
  final bool siteLoading;
  final bool success;

  final List<AddressModel> addresses;

  final List<SiteNameModel> sites;
  final SiteNameModel? selectedSite;

  final String fullName;
  final String mobile;
  final String address;
  final String landmark;
  final String city;
  final String stateName;
  final String pincode;
  final String type;

  final String? errorMessage;

  final AddressModel? selectedAddress;

  const AddressState({
    this.loading = false,
    this.siteLoading = false,
    this.success = false,
    this.addresses = const [],
    this.sites = const [],
    this.selectedSite,
    this.fullName = '',
    this.mobile = '',
    this.address = '',
    this.landmark = '',
    this.city = '',
    this.stateName = '',
    this.pincode = '',
    this.type = 'Home',
    this.errorMessage,
    this.selectedAddress,
  });

  AddressState copyWith({
    bool? loading,
    bool? siteLoading,
    bool? success,
    List<AddressModel>? addresses,
    List<SiteNameModel>? sites,
    SiteNameModel? selectedSite,
    String? fullName,
    String? mobile,
    String? address,
    String? landmark,
    String? city,
    String? stateName,
    String? pincode,
    String? type,
    String? errorMessage,
    bool clearError = false,
    AddressModel? selectedAddress,
  }) {
    return AddressState(
      loading: loading ?? this.loading,
      siteLoading: siteLoading ?? this.siteLoading,
      success: success ?? this.success,
      addresses: addresses ?? this.addresses,
      sites: sites ?? this.sites,
      selectedSite: selectedSite ?? this.selectedSite,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      pincode: pincode ?? this.pincode,
      type: type ?? this.type,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    siteLoading,
    success,
    addresses,
    sites,
    selectedSite,
    fullName,
    mobile,
    address,
    landmark,
    city,
    stateName,
    pincode,
    type,
    errorMessage,
  ];
}
