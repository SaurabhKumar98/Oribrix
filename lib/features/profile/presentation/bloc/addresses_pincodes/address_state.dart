import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';

class AddressState extends Equatable {
  final bool loading;

  final bool success;

  final List<AddressModel> addresses;

  final String fullName;

  final String mobile;

  final String address;

  final String landmark;

  final String city;

  final String stateName;

  final String pincode;

  final String type;

  const AddressState({
    this.loading = false,
    this.success = false,
    this.addresses = const [],
    this.fullName = '',
    this.mobile = '',
    this.address = '',
    this.landmark = '',
    this.city = '',
    this.stateName = '',
    this.pincode = '',
    this.type = 'Home',
  });

  AddressState copyWith({
    bool? loading,
    bool? success,
    List<AddressModel>? addresses,
    String? fullName,
    String? mobile,
    String? address,
    String? landmark,
    String? city,
    String? stateName,
    String? pincode,
    String? type,
  }) {
    return AddressState(
      loading: loading ?? this.loading,
      success: success ?? this.success,
      addresses: addresses ?? this.addresses,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      pincode: pincode ?? this.pincode,
      type: type ?? this.type,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    success,
    addresses,
    fullName,
    mobile,
    address,
    landmark,
    city,
    stateName,
    pincode,
    type,
  ];
}
