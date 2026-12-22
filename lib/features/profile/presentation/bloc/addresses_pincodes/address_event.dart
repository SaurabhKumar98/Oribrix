import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

abstract class AddressEvent extends Equatable {
  const AddressEvent();

  @override
  List<Object?> get props => [];
}

class AddressInitialLoaded extends AddressEvent {
  const AddressInitialLoaded();
}

class SetDefaultAddress extends AddressEvent {
  final String id;

  const SetDefaultAddress({required this.id});

  @override
  List<Object?> get props => [id];
}

class FullNameChanged extends AddressEvent {
  final String value;

  const FullNameChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class AlternateMobileChanged extends AddressEvent {
  final String value;

  const AlternateMobileChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class MobileChanged extends AddressEvent {
  final String value;

  const MobileChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class AddressChanged extends AddressEvent {
  final String value;

  const AddressChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class LandmarkChanged extends AddressEvent {
  final String value;

  const LandmarkChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class CityChanged extends AddressEvent {
  final String value;

  const CityChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class StateChanged extends AddressEvent {
  final String value;

  const StateChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class PincodeChanged extends AddressEvent {
  final String value;

  const PincodeChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class AddressTypeChanged extends AddressEvent {
  final String value;

  const AddressTypeChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class SaveAddressPressed extends AddressEvent {
  const SaveAddressPressed();
}

class LoadSiteNames extends AddressEvent {
  const LoadSiteNames();
}

class SiteChanged extends AddressEvent {
  /// null = user cleared / did not select a site
  final SiteNameModel? site;

  const SiteChanged(this.site);

  @override
  List<Object?> get props => [site];
}

class UpdateAddressPressed extends AddressEvent {
  const UpdateAddressPressed();

  @override
  List<Object?> get props => [];
}

class UpdateAddressEvent extends AddressEvent {
  final String addressId;
  final String? siteId;
  final String fullName;
  final String mobileNo;
  final String alternateMobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final String pinCode;
  final String addressType;

  const UpdateAddressEvent({
    required this.addressId,
    this.siteId,
    required this.fullName,
    required this.mobileNo,
    this.alternateMobileNo = '',
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.addressType,
  });

  @override
  List<Object?> get props => [
    addressId,
    siteId,
    fullName,
    mobileNo,
    alternateMobileNo,
    address,
    landmark,
    city,
    state,
    pinCode,
    addressType,
  ];
}

class DeleteAddress extends AddressEvent {
  final String addressId;
  const DeleteAddress(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

class AddressesLoadMore extends AddressEvent {
  const AddressesLoadMore();
}

class HouseNumberChanged extends AddressEvent {
  final String value;

  const HouseNumberChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class HomeAddressUpdated extends AddressEvent {
  final String addressId;

  const HomeAddressUpdated(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

class HomeLiveLocationUpdated extends AddressEvent {
  final double lattitude;
  final double longitude;

  const HomeLiveLocationUpdated({
    required this.lattitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [lattitude, longitude];
}

/// Prefill add-address fields from GPS (house/building left empty).
class PrefillAddressFromLiveLocation extends AddressEvent {
  final String address;
  final String landmark;
  final String city;
  final String state;
  final String pincode;
  final double latitude;
  final double longitude;

  const PrefillAddressFromLiveLocation({
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [
    address,
    landmark,
    city,
    state,
    pincode,
    latitude,
    longitude,
  ];
}
