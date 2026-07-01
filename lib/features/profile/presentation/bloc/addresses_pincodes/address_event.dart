import 'package:equatable/equatable.dart';

abstract class AddressEvent extends Equatable {
  const AddressEvent();

  @override
  List<Object?> get props => [];
}

class AddressInitialLoaded extends AddressEvent {
  const AddressInitialLoaded();
}

class SetDefaultAddress extends AddressEvent {
  final int index;

  const SetDefaultAddress(this.index);

  @override
  List<Object?> get props => [index];
}

class FullNameChanged extends AddressEvent {
  final String value;

  const FullNameChanged(this.value);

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
